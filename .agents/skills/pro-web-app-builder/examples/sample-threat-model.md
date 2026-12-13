# Threat Model: Team Workspace Collaboration Platform

## Overview
- **Feature**: Team Workspace (real-time docs, tasks, chat, files)
- **Owner**: Platform Security Team
- **Date**: 2024-01-15
- **Version**: 1.0
- **Reviewers**: Security Lead, Backend Lead, Privacy Officer, Engineering Director

## System Context
### Assets (What We Protect)
| Asset | Classification | Impact if Compromised |
|-------|----------------|----------------------|
| User PII (email, name, avatar) | Confidential | High — regulatory (GDPR/CCPA), trust, phishing |
| Workspace content (docs, tasks, comments) | Confidential | High — IP, business strategy, customer data |
| Authentication tokens (JWT, refresh) | Restricted | Critical — account takeover, lateral movement |
| Payment/billing data (Stripe tokens) | Restricted | Critical — financial fraud, PCI DSS |
| API keys / integrations secrets | Restricted | Critical — supply chain, third-party access |
| Audit logs | Confidential | Medium — forensic integrity, compliance |

### Actors
| Actor | Trust Level | Access |
|-------|-------------|--------|
| End User (Member) | Low | Own workspace data, public APIs |
| Workspace Admin | Medium | All workspace data, member management |
| Workspace Owner | High | Workspace deletion, billing, ownership transfer |
| Support Agent | Medium | Scoped read (with user consent), no write |
| Platform Admin | High | All tenant data (break-glass, audited) |
| Attacker (External) | None | Public endpoints, phishing targets |
| Compromised User | Medium | Own session, attempts privilege escalation |
| Malicious Integration | Low | OAuth-scoped access to authorized workspaces |

### Trust Boundaries
```
┌─────────────────────────────────────────────────────────────────┐
│                        INTERNET                                   │
└─────────────────────────────┬───────────────────────────────────┘
                              │ HTTPS/TLS 1.3
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      VERCEL EDGE / CDN                           │
│  • WAF (rate limit, bot detection, OWASP CRS)                   │
│  • Static asset caching                                          │
│  • Edge middleware (auth validation, geo-blocking)              │
└─────────────────────────────┬───────────────────────────────────┘
                              │ HTTPS/TLS 1.3
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    NEXT.JS APPLICATION (VERCEL)                 │
│  • Server Components (RSC)                                       │
│  • API Routes (REST + Server Actions)                           │
│  • Auth: Supabase JWT verification (JWKS)                       │
│  • Rate limiting (per-user, per-IP)                             │
│  • Input validation (Zod schemas)                               │
└─────────────────────────────┬───────────────────────────────────┘
                              │ Supabase Client (mTLS)
              ┌───────────────┼───────────────┐
              ▼               ▼               ▼
    ┌───────────────┐ ┌───────────────┐ ┌───────────────┐
    │  POSTGRESQL   │ │  REALTIME     │ │   STORAGE     │
    │  (Supabase)   │ │  (WebSocket)  │ │   (S3)        │
    │  • RLS Policies│ │  • Presence   │ │  • Signed URLs│
    │  • Row Level   │ │  • Broadcast  │ │  • Virus Scan │
    │    Security    │ │  • Postgres   │ │  • CDN        │
    │  • PITR        │ │    Changes    │ └───────────────┘
    └───────────────┘ └───────────────┘
              │
              ▼
    ┌───────────────────────┐
    │   EXTERNAL SERVICES   │
    │  • Resend (Email)     │
    │  • Slack/Discord      │
    │    (Webhooks)         │
    │  • Stripe (Billing)   │
    └───────────────────────┘
```

### Data Flows
| Flow | From | To | Data | Protection |
|------|------|----|------|------------|
| User Login | Browser | Supabase Auth | Email, password | TLS 1.3, bcrypt (server), rate limit |
| Document Edit | Browser | Next.js API → Realtime | Document ops (Yjs) | TLS, RLS, OT/CRDT conflict resolution |
| File Upload | Browser | Supabase Storage | File bytes, metadata | TLS, signed URLs, type validation, virus scan |
| Payment | Browser | Stripe.js → Stripe | Tokenized card | TLS, no PAN touches our servers |
| Email Notification | Next.js | Resend API | Email content, recipient | TLS, API key, no PII in logs |
| Webhook Delivery | Next.js | Slack/Discord | Event payload | TLS, HMAC signature verification |
| Analytics | Browser | PostHog | Event data (anonymized) | TLS, no PII, opt-out respected |

## STRIDE Analysis

| Threat | Target | Likelihood | Impact | Existing Controls | Mitigation Needed | Verification Test | Residual Risk |
|--------|--------|------------|--------|-------------------|-------------------|-------------------|---------------|
| **Spoofing** | | | | | | | |
| S1: Session hijack via token theft | Auth tokens | Medium | Critical | HttpOnly Secure SameSite=Strict cookies, short JWT expiry (15m), refresh token rotation | Implement token binding (device fingerprint), suspicious activity detection | Auth bypass test suite, token theft simulation | Low |
| S2: Impersonation via OAuth account linking | OAuth flow | Low | High | State parameter, PKCE, domain allowlist | Step-up auth for linking, email notification on new link | OAuth flow penetration test | Low |
| S3: API key leakage in client bundle | Build artifacts | Medium | High | No secrets in client bundle, server-only env vars | Secret scanning in CI, runtime validation | SAST + secret scan in pipeline | Low |
| **Tampering** | | | | | | | |
| T1: Document content injection (XSS) | Collaborative editor | Medium | High | DOMPurify sanitization, CSP, Yjs schema validation | Content Security Policy strict mode, mutation observer tests | XSS test suite (stored, reflected, DOM) | Low |
| T2: Task/data mutation via IDOR | API endpoints | Medium | High | RLS policies, server-side authorization checks | Comprehensive authz test matrix (100+ scenarios) | Automated authz regression tests | Low |
| T3: File upload bypass (webshell) | Storage upload | Low | Critical | Type validation, magic bytes, virus scan, signed URLs, no execution | Block double extensions, enforce Content-Disposition: attachment | File upload penetration test | Low |
| T4: Realtime message injection | WebSocket/Realtime | Low | Medium | Server-side validation of broadcast payloads, RLS on changes | Schema validation on all realtime events | Fuzzing realtime protocol | Low |
| **Repudiation** | | | | | | | |
| R1: Audit log tampering | Audit log table | Low | Medium | Append-only table, no DELETE/UPDATE policies, pg_audit | Cryptographic log signing (hash chain), WORM storage | Log integrity verification job | Low |
| R2: Action denial (user claims didn't act) | User actions | Low | Medium | Request IDs, IP logging, device fingerprint | Non-repudiation: signed action receipts for critical ops | Audit log completeness test | Low |
| **Information Disclosure** | | | | | | | |
| I1: Cross-tenant data leak via RLS bypass | Database queries | Low | Critical | RLS on all tenant tables, policy-as-code, test suite | Automated RLS test generation, periodic penetration test | 200+ RLS test cases in CI | Low |
| I2: Error message leakage | API error responses | Medium | Medium | RFC 7807 errors, no stack traces in prod, generic messages | Error catalog review, automated error response scanning | Contract tests for error shapes | Low |
| I3: Presence data exposure | Realtime presence | Medium | Low | Presence scoped to workspace members only | Minimize presence data (no PII), user-controlled visibility | Realtime authorization test | Low |
| I4: Search index leakage | Search results | Low | Medium | Search respects RLS, pg_trgm on secured columns | Search integration tests with cross-tenant data | Search authorization tests | Low |
| **Denial of Service** | | | | | | | |
| D1: Realtime connection exhaustion | WebSocket server | Medium | High | Connection limits per user/IP, Supabase manages | Client-side backoff, connection pooling, circuit breaker | Load test 10x expected connections | Medium |
| D2: Large document sync DoS | Yjs/CRDT sync | Low | Medium | Document size limits (10MB), operation rate limits | Chunked sync, progressive loading, abusive client detection | Stress test large documents | Low |
| D3: Search query DoS (ReDoS) | Full-text search | Low | Medium | Query timeout, complexity limits, pg_trgm not regex | Input sanitization, query plan analysis | Malicious query fuzzing | Low |
| D4: File upload storage exhaustion | Supabase Storage | Low | High | Per-user quotas, workspace quotas, virus scan blocks | Alerting on quota usage, auto-cleanup orphaned files | Quota enforcement tests | Low |
| **Elevation of Privilege** | | | | | | | |
| E1: Member → Admin escalation | Role management API | Low | Critical | Server-side role checks, RLS, audit log | Authorization test matrix, invariant: only Owner changes Owner | Negative authz test suite | Low |
| E2: Support agent privilege abuse | Support tooling | Low | High | Scoped access, time-limited, user consent, full audit | Just-in-time access, session recording, break-glass procedure | Support access audit | Low |
| E3: Service account key compromise | CI/CD, automation | Low | Critical | Short-lived tokens (OIDC), least privilege, rotation | Workload identity federation, no long-lived keys | Secret rotation drill | Low |

## Abuse Cases
| Abuse Case | Description | Mitigation |
|------------|-------------|------------|
| Credential Stuffing | Automated login with breached credentials | Rate limit (5/min/IP), CAPTCHA after 3 failures, MFA, breach detection (HaveIBeenPwned), device fingerprinting |
| Workspace Enumeration | Guessing workspace slugs | UUID-based workspace IDs (not slugs in URLs), 404 for both not-found and no-access |
| Collaborative Editor Abuse | Spamming edits, large payloads | Operation rate limit (100 ops/sec/user), payload size limit, abusive pattern detection |
| File Type Confusion | Upload .html as .jpg, serve as HTML | Magic bytes validation, Content-Type enforcement, Content-Disposition: attachment, CSP sandbox |
| Invitation Link Abuse | Sharing invite links publicly | Expiring links (7 days), one-time use option, domain allowlist, SSO enforcement (paid) |
| Webhook Replay | Replaying Stripe/Slack webhooks | Idempotency keys, timestamp validation (5 min window), signature verification |
| Search Scraping | Enumerating all content via search | Rate limit search, cursor-based pagination, no offset pagination, require auth |
| Real-time Spam | Flooding presence/broadcast channels | Per-user message rate limits, channel capacity limits, abusive client disconnect |

## Security Requirements (From Analysis)
| Req ID | Requirement | Priority | Verification Method |
|--------|-------------|----------|---------------------|
| SEC-001 | All mutations require server-side authorization check (RLS + code) | P0 | Automated authz test matrix |
| SEC-002 | JWT tokens: 15min access, 7d refresh with rotation, HttpOnly Secure SameSite=Strict | P0 | Auth config audit + penetration test |
| SEC-003 | File uploads: validate magic bytes, scan for malware, serve with attachment disposition | P0 | File upload penetration test |
| SEC-004 | RLS policies on ALL tenant-scoped tables; test coverage ≥ 95% | P0 | Automated RLS test generation |
| SEC-005 | Real-time events validated server-side before broadcast | P0 | Realtime fuzzing test |
| SEC-006 | API rate limiting: 100 req/min/user, 1000 req/min/IP; adaptive for auth endpoints | P1 | Load test + rate limit verification |
| SEC-007 | CSP: script-src 'self' 'nonce-*' ; object-src 'none' ; frame-ancestors 'none' | P1 | CSP evaluation in CI |
| SEC-008 | All external webhooks verified via HMAC signature + timestamp | P1 | Webhook integration tests |
| SEC-009 | Audit logging for all mutating operations + auth events; tamper-evident | P1 | Audit log completeness test |
| SEC-010 | Dependency scanning (SCA) in CI; block critical/high; auto-PR for patches | P1 | CI pipeline verification |
| SEC-011 | Secret scanning in CI (TruffleHog); pre-commit hook; no secrets in history | P1 | CI pipeline verification |
| SEC-012 | Annual penetration test; quarterly internal; bug bounty program | P2 | Schedule + report tracking |
| SEC-013 | Security headers: HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy | P2 | Header scanning in CI |
| SEC-014 | MFA enforcement for admins/owners; optional for members (v1.1 mandatory) | P2 | Auth flow test |
| SEC-015 | Data encryption: TLS 1.3 in transit, AES-256 at rest (Supabase managed) | P2 | Infrastructure audit |

## Supabase-Specific Safeguards
| Area | Safeguard | Implementation |
|------|-----------|----------------|
| **RLS** | Policy-as-code in `supabase/policies/` | Git-managed, CI-validated, migration-linked |
| **Auth** | Custom JWT claims (workspace_id, role) | `auth.hook_custom_jwt` edge function |
| **Realtime** | Row-level subscriptions with RLS | `supabase.realtime` with `filter` parameter |
| **Storage** | Signed URLs with short TTL (1hr); virus scan webhook | `storage.createSignedUrl`, ClamAV on upload |
| **Edge Functions** | Rate limiting, auth validation, input sanitization | Deno runtime, shared middleware |
| **PITR** | Point-in-time recovery enabled (7 days) | Supabase dashboard + automated restore test |
| **Network** | Private networking (VPC peering) for compute add-ons | Supabase network restrictions |
| **Secrets** | Vault-managed secrets; never in env vars | `supabase secrets` CLI |

## File Upload Safety Checklist
- [ ] Client-side: File type allowlist (images, PDF, text, code); max 50MB
- [ ] Server-side: Magic bytes verification (libmagic)
- [ ] Server-side: Extension matches content type
- [ ] Server-side: No double extensions (.php.jpg blocked)
- [ ] Server-side: Filename sanitized (no path traversal)
- [ ] Storage: Signed URLs only (no public buckets)
- [ ] Storage: Content-Disposition: attachment for non-images
- [ ] Storage: Virus scan async (ClamAV); quarantine on detection
- [ ] Storage: CDN with CSP sandbox for preview
- [ ] Database: Metadata only (path, size, type, scan status)
- [ ] Cleanup: Orphaned file detection (daily job)

## Webhook Verification Checklist
- [ ] Stripe: Verify `stripe-signature` header with endpoint secret
- [ ] Slack: Verify `X-Slack-Signature` with signing secret
- [ ] Discord: Verify `X-Signature-Ed25519` with public key
- [ ] Resend: Verify `Resend-Signature` with webhook secret
- [ ] Generic: Timestamp within 5 minutes; replay protection via idempotency key
- [ ] All: Respond 2xx within 10s; async processing via queue
- [ ] All: Dead letter queue for failed deliveries; alerting

## Authorization Test Matrix (Sample)
| Resource | Owner | Admin | Member | Viewer | Support | Platform Admin |
|----------|-------|-------|--------|--------|---------|----------------|
| Workspace: Read | ✓ | ✓ | ✓ | ✓ | ✓* | ✓† |
| Workspace: Update | ✓ | ✓ | ✗ | ✗ | ✗ | ✓† |
| Workspace: Delete | ✓ | ✗ | ✗ | ✗ | ✗ | ✓† |
| Member: Invite | ✓ | ✓ | ✗ | ✗ | ✗ | ✓† |
| Member: Remove | ✓ | ✓ | ✗ | ✗ | ✗ | ✓† |
| Member: Change Role | ✓ | ✓* | ✗ | ✗ | ✗ | ✓† |
| Document: Create | ✓ | ✓ | ✓ | ✗ | ✗ | ✓† |
| Document: Read | ✓ | ✓ | ✓ | ✓ | ✓* | ✓† |
| Document: Update | ✓ | ✓ | ✓ | ✗ | ✗ | ✓† |
| Document: Delete | ✓ | ✓ | ✓* | ✗ | ✗ | ✓† |
| Task: Create | ✓ | ✓ | ✓ | ✗ | ✗ | ✓† |
| Task: Assign | ✓ | ✓ | ✓* | ✗ | ✗ | ✓† |
| File: Upload | ✓ | ✓ | ✓ | ✗ | ✗ | ✓† |
| File: Download | ✓ | ✓ | ✓ | ✓ | ✓* | ✓† |
| Billing: Manage | ✓ | ✗ | ✗ | ✗ | ✗ | ✓† |
| Audit Log: Read | ✓ | ✓ | ✗ | ✗ | ✓* | ✓† |

* With user consent / scoped access
† Break-glass, fully audited, time-limited

## Review & Approval
| Role | Name | Date | Status |
|------|------|------|--------|
| Security Lead | | | |
| Backend Lead | | | |
| Privacy Officer | | | |
| Engineering Director | | | |

---

*Threat model reviewed quarterly or on significant architecture changes. Next review: 2024-04-15*