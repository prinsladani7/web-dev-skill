# Security Baseline and Threat Model

## Standards & Frameworks

- **OWASP Top 10:2025** - Risk awareness index (includes supply-chain failures and exceptional conditions)
- **OWASP ASVS 5.0.0** - Verifiable technical requirements catalogue (stable release 30 May 2025)
- **OWASP API Security Top 10:2023** - API-specific risk (BOLA, broken authentication, resource consumption, SSRF)
- **NIST SSDF v1.1** - Secure Software Development Framework (published February 2022)
- **NIST CSF 2.0** - Cybersecurity Framework (Govern, Identify, Protect, Detect, Respond, Recover)
- **OWASP Threat Dragon** - Threat-model diagramming and threat listing

## Threat Modeling (Mandatory for Every Meaningful Feature)

For each feature, identify:
1. **Assets** - What data and capabilities are valuable?
2. **Actors** - Who interacts with the system (users, admins, attackers, systems)?
3. **Trust Boundaries** - Where does trust change (client/server, tenant boundaries, service boundaries)?
4. **Data Flows** - How does data move through the system?
5. **Entry Points** - Where can attackers interact (APIs, forms, uploads, webhooks)?
6. **Abuse Cases** - How could features be misused?
7. **Dependencies** - What external systems are relied upon?
8. **Failure Impact** - What happens if this feature fails or is compromised?

Apply **STRIDE**: Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege.

Document: Mitigation, Verification Test, Residual Risk.

## High-Value Assets to Inventory

- User credentials, sessions, refresh tokens, password-reset tokens, MFA recovery codes
- Personal data, private messages, documents, location, health, financial, child-related data
- Tenant boundaries, roles, admin functions, billing entitlements, audit logs
- Payment intents, invoices, refunds, inventory, bookings, payout instructions
- API credentials, cloud tokens, webhook secrets, encryption keys, source code, CI/CD secrets
- Backups, database exports, object storage, logs, analytics data, support tooling

## 15-Point Security Checklist

| No. | Control | Implementation Rule | Verification Evidence |
|-----|---------|---------------------|----------------------|
| 01 | API keys out of frontend | Keep privileged keys and provider secrets server-side. Public client keys may be acceptable only when explicitly designed as publishable keys and all backend data policies are correctly enforced. | Search built assets, source maps, repo and browser requests; confirm exposed keys are low-privilege and intended public |
| 02 | .env in .gitignore | Ignore local secret files, commit a sanitized example, use secret managers for deployments, and scan repository history. Gitignore does not erase already committed secrets. | Secret scanner on current tree and history; rotate any exposed credentials |
| 03 | Supabase RLS on | Enable RLS on exposed tables; write policies per SELECT/INSERT/UPDATE/DELETE; test user, tenant, anonymous and service contexts. | Cross-user and cross-tenant tests prove isolation; no client bypass through privileged key |
| 04 | Auth on protected routes | Classify routes as public, authenticated, role-protected or resource-authorized. Enforce checks on server actions/API/data access, not only client middleware. | Direct API tests for anonymous, wrong role, wrong tenant and owner mismatch |
| 05 | Rate limiting | Use endpoint-aware limits across IP/account/token/tenant; tune auth and sensitive business flows tightly. Prefer progressive delay and abuse detection over victim-lockout-only policies. | Load/abuse tests; distributed enforcement; safe behavior behind trusted proxies |
| 06 | Input validation | Validate type, length, format, range, enum, structure and business rules at the server boundary. Reject unknown sensitive fields; parameterize DB access; encode output by context. | Schema tests, boundary tests, fuzz tests and injection regression tests |
| 07 | HTTPS everywhere | Use valid TLS, redirect HTTP to HTTPS, HSTS after rollout confidence, secure cookies, and HTTPS for callbacks/assets/APIs. TLS 1.3 preferred where supported; maintain compatible secure configuration. | TLS/config scan, redirect test, cookie flag inspection, mixed-content scan |
| 08 | CORS locked down | Allow only necessary origins, methods and headers. Do not reflect arbitrary Origin. CORS is browser access policy, not authentication or authorization. | Preflight and actual-request tests from allowed and hostile origins |
| 09 | Webhook signatures checked | Verify provider signature against exact raw body, enforce timestamp/replay controls, deduplicate event IDs, and process idempotently. | Invalid signature, stale signature, duplicate event and reordered event tests |
| 10 | No stack traces in user errors | Return safe messages and opaque correlation IDs. Keep detailed diagnostics in protected logs with redaction. | Force server exception; confirm response contains no stack/path/query secrets |
| 11 | Dependency audit before deploy | Run SCA for direct/transitive packages, containers and build tools; inspect lockfile changes, advisories, exploitability and remediation. | CI report; documented exceptions with owner and deadline |
| 12 | Admin routes protected | Separate admin permissions, step-up auth/MFA, least privilege, audit events, rate limits and explicit server-side policy. | Negative tests for every admin action and audit record verification |
| 13 | Expiring reset links | Use cryptographically random, single-use, short-lived tokens; store securely; invalidate after use; avoid account enumeration. | Expired, reused, tampered, wrong-user and concurrent-use tests |
| 14 | MFA on GitHub and hosting | Enable MFA/passkeys/security keys for source control, cloud, deployment, DNS and payment consoles; restrict tokens and review third-party app access. | Organization access review and MFA enforcement evidence |
| 15 | Daily backups (RPO/RTO-driven) | Define RPO/RTO, backup frequency, point-in-time recovery, encryption, isolated credentials, immutability and retention. Daily is not enough if RPO is 15 minutes. | Scheduled restore drills; measured recovery time and data-loss window |

## Authorization Tests (Mandatory for Authenticated Products)

- User A cannot read, update, export or delete User B records by changing an ID, slug, UUID, query parameter or request body.
- User in Tenant A cannot see Tenant B rows, search results, storage objects, exports, metrics, notifications or cached responses.
- Changing a role field or plan field in the request cannot grant privilege or billing entitlements.
- Removed users and revoked sessions lose access within the documented revocation window.
- Admin-only actions fail for normal users even when endpoints are called directly without using the UI.
- Object ownership is checked on every nested resource and bulk operation; batch endpoints do not skip per-object policy checks.

## Common Web/API Risks and Controls

| Risk | Controls to Implement |
|------|----------------------|
| XSS | Context-aware output encoding; safe templating; avoid unsafe HTML; sanitize only where rich HTML is needed; CSP as defense-in-depth |
| CSRF | Anti-CSRF tokens for cookie-authenticated state changes; SameSite cookie strategy; origin checks as defense-in-depth; no state change via GET |
| SQL/NoSQL Injection | Parameterized queries; strict query schema; no string-concatenated filters; safe operator allowlists |
| SSRF | Do not accept arbitrary full URLs where avoidable; allowlist host and scheme; resolve and validate all IPs; block metadata/private ranges; defend against DNS rebinding; enforce egress controls |
| IDOR/BOLA | Server-side object-level authorization for each referenced object; never trust IDs or client-supplied tenant IDs |
| Mass Assignment | Explicit writable fields / DTO allowlist; do not bind request body directly to privileged models |
| Session Theft | Secure cookie flags; short-lived access where appropriate; refresh rotation; revoke; CSRF protections; protect tokens from XSS and logs |
| CORS Misconfiguration | Explicit origin allowlist; credentials only for required origins; never wildcard credentialed responses |
| Clickjacking | CSP frame-ancestors and/or suitable framing policy based on embedding needs |
| Sensitive Data Leakage | Minimize response fields; redact logs; no PII in URL/query when avoidable; disable verbose production errors |
| Supply-Chain Compromise | Lockfiles, provenance, trusted registries, dependency review, SCA, protected CI, minimal build permissions |
| Denial of Service / Abuse | Rate limits, quotas, payload limits, pagination caps, expensive-operation protection, WAF/CDN and graceful degradation |

## Supabase-Specific Safeguards

- Current Supabase documentation distinguishes **publishable keys** (safe for browser/mobile when designed as public) from **secret keys** (server-only, elevated, and bypassing RLS). Legacy `anon` and `service_role` keys are documented as equivalents in privilege level; new key names are being adopted and legacy deprecation timing is evolving. Verify current key guidance at implementation time.
- Never place a secret/service_role key in `VITE_`, `NEXT_PUBLIC_`, public runtime config, source maps, mobile app bundles or client storage.
- Enable RLS on every table exposed through the Data API; write explicit policies and test the negative cases. RLS is not a substitute for application-level business validation or secure admin operations.
- Use `SECURITY DEFINER` functions only when necessary; set a safe `search_path`, minimize privileges and test execution context.
- Keep privileged DB tasks in server-only functions with narrow inputs and explicit authorization; do not trust the client to choose a `user_id`, `tenant_id`, price or role.

## File-Upload Safety

- Allow only business-required extensions and formats; validate extension, claimed MIME type and file signature/content rather than trusting any one signal.
- Enforce byte-size, image dimensions, page count, decompression/processing time and per-user quota limits before expensive processing.
- Generate random server-side object names; store files outside the web root or in isolated object storage; prevent execution and public listing by default.
- Scan untrusted files for malware where risk warrants; consider content disarm/reconstruction for office documents; re-encode images; treat SVG and HTML as active content.
- Authorize upload and download independently. Use short-lived signed URLs with narrow object scope; set safe content disposition and content type.
- Protect against path traversal, archive bombs, polyglot files, parser vulnerabilities, oversized payloads and cross-tenant object access.

## Webhook Verification Checklist

- Verify signature with official provider SDK or documented cryptographic routine.
- Use the exact raw body if the signature scheme requires it; parsing/re-serializing JSON can change bytes.
- Validate timestamp or nonce and reject replays outside provider policy.
- Store provider event ID and idempotently apply once; handle duplicate and out-of-order delivery.
- Return provider-expected status quickly, enqueue longer work, and retain a replay/repair path.
- Never log full secrets, payment data, or sensitive event payloads.

## Threat Model Template

```
Feature / diagram / owner:
Assets and impact if lost or changed:
Actors and privileges:
Trust boundaries / entry points / data flows:
STRIDE threats / abuse cases:
Existing controls:
Mitigation and owner:
Verification test:
Residual risk / expiry / approver:
```