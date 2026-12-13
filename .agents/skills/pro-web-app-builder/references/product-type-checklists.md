# Product-Type Specialized Checklists

Use the checklist matching your product type. Every product also must satisfy the universal baseline (security-baseline.md, accessibility.md, testing-and-qa.md, seo-and-performance.md, privacy-and-legal.md).

---

## 1. SaaS Application (B2B Multi-Tenant)

### Core Requirements
- [ ] Tenant isolation at database, API, cache, queue, storage, and search layers
- [ ] Role-based access control (Owner, Admin, Member, Viewer, Custom) with resource-scoped permissions
- [ ] Invitation flow with token expiry, role pre-assignment, and re-invitation
- [ ] Billing integration: plans, metered usage, trials, upgrades/downgrades, proration, invoices, payment methods
- [ ] Usage dashboards with quota visualization and overage handling
- [ ] Audit log: all admin actions, permission changes, data exports, security events (immutable, queryable)
- [ ] SSO/SAML/OIDC per tenant; SCIM provisioning; JIT provisioning option
- [ ] Custom domain support with TLS automation (ACME/Let's Encrypt or provider-managed)
- [ ] Data residency / region selection per tenant (if multi-region)
- [ ] Impersonation with audit trail and time-bound sessions (support/debugging)
- [ ] Feature flags per tenant/plan; gradual rollout controls
- [ ] API access: tenant-scoped tokens, rate limits, webhooks, API keys rotation
- [ ] Onboarding wizard: tenant setup, user invite, sample data, checklist
- [ ] Deprovisioning: data export, retention grace period, hard delete with confirmation

### Quality Gates
- Cross-tenant authorization tests in CI (automated negative tests)
- Load test per-tenant and cross-tenant noise neighbor scenarios
- Failover / RPO-RTO drill per region

---

## 2. E-Commerce / Marketplace

### Core Requirements
- [ ] Product catalog: variants, bundles, inventory, pricing rules, categories, attributes, SEO
- [ ] Cart persistence: guest + authenticated; merge on login; TTL; recoverable
- [ ] Checkout: guest + account; address validation; shipping rates; tax calculation; promo codes; gift cards
- [ ] Payments: hosted fields / tokenization; 3DS/SCA; split payments (marketplace); refunds; disputes; webhooks
- [ ] Orders: state machine (pending → confirmed → fulfilled → delivered/returned); timestamps; history; emails/SMS
- [ ] Inventory: reservation on cart/checkout; release on expiry/cancel; oversell protection; backorder; multi-location
- [ ] Returns/RMA: customer portal; rules by category; restocking; label generation; refund to original method
- [ ] Seller dashboard (marketplace): onboarding, KYC, payouts, commissions, disputes, analytics
- [ ] Search & filtering: faceted, typo-tolerant, synonyms, personalization, merchandising rules
- [ ] Recommendations: related, upsell, cross-sell, recently viewed, trending
- [ ] Reviews/Q&A: moderation, verified purchase badge, media upload, helpful votes
- [ ] Loyalty: points, tiers, referrals, expiration, redemption rules
- [ ] Analytics: funnel, cohort, AOV, LTV, CAC, channel attribution
- [ ] Compliance: PCI SAQ (scope per integration), tax nexus, digital goods VAT, age-restricted

### Quality Gates
- Payment webhook idempotency + replay tests
- Inventory race condition tests (concurrent checkout)
- Order state machine transition tests (all valid/invalid transitions)
- Load test checkout flow at 3x peak Black Friday projection

---

## 3. Content / Publishing / Media

### Core Requirements
- [ ] CMS: blocks/sections, versioning, preview, scheduling, multisite, localization, media library
- [ ] Editorial workflow: draft → review → approve → publish; roles; comments; assignments
- [ ] SEO: per-page meta, OG/Twitter cards, canonical, structured data (Article, NewsArticle, LiveBlogPosting)
- [ ] Performance: ISR/edge caching; image optimization; font subsetting; critical CSS; CDN purge on publish
- [ ] Paywall/metering: cookie/server-side; flexible rules (article count, time, referral source); bypass for crawlers
- [ ] Subscriptions: entitlements, grace periods, gift subs, corporate/bulk, churn reduction flows
- [ ] Comments/community: threading, moderation queue, trust levels, spam detection, SSO
- [ ] Newsletter: compose, segment, A/B test, deliverability (DKIM/DMARC/SPF), unsubscribe, archive
- [ ] Audio/Video: transcoding, adaptive streaming (HLS/DASH), DRM option, chapters, transcripts, captions
- [ ] Syndication: RSS/Atom/JSON Feed, IndexNow, AMP (if needed), social auto-post
- [ ] Analytics: content performance, scroll depth, attention time, subscriber conversion, referral sources
- [ ] Accessibility: WCAG 2.2 AA mandatory for public content; transcripts/captions for all media

### Quality Gates
- Lighthouse CI on every publish (performance, SEO, accessibility)
- Structured data validation in CI (Schema.org validator)
- Cache invalidation latency < 30s globally after publish
- Paywall bypass test for Googlebot/Bingbot

---

## 4. Fintech / Banking / Payments

### Core Requirements
- [ ] Ledger: double-entry, immutable, append-only; account hierarchy; currency support; reconciliation
- [ ] KYC/AML: document verification, sanctions screening, PEP monitoring, ongoing monitoring, case management
- [ ] Authentication: MFA mandatory (passkey/TOTP/SMS), step-up for high-value, device trust, session binding
- [ ] Authorization: transaction limits (daily, per-txn, velocity), 3DS, risk scoring, decline codes, MCC restrictions
- [ ] Cards: issuance (virtual/physical), tokenization (network/DPAN), controls (spend, merchant, geo), lifecycle
- [ ] Transfers: ACH, wire, RTP, SWIFT, internal; cutoffs, settlement tracking, returns, investigations
- [ ] Compliance: PCI DSS Level 1, SOC 2 Type II, GLBA, Reg E, state money transmitter licenses
- [ ] Fraud: real-time rules engine, ML scoring, 3DS challenge, manual review queue, chargeback automation
- [ ] Disputes: evidence collection, representment, arbitration, write-off, reporting
- [ ] Reporting: regulatory (CTR, SAR, 1099), customer statements, reconciliation, audit trails
- [ ] Data: encryption at rest (HSM/KMS), in transit (TLS 1.3), field-level for PII/PAN; key rotation
- [ ] Incident: runbooks for fraud spikes, provider outages, data breach, regulatory inquiry

### Quality Gates
- Ledger integrity tests (balance invariants, double-entry verification)
- Chaos testing: provider failures, network partitions, clock skew
- Penetration test quarterly; bug bounty program
- Regulatory exam readiness (evidence package auto-generated)

---

## 5. Healthcare / HIPAA / Clinical

### Core Requirements
- [ ] BAA: signed with all processors (cloud, email, analytics, support, backup, AI vendors)
- [ ] PHI Inventory: every field, table, log, backup, cache, queue, export tagged; data map current
- [ ] Access Control: role-based (clinician, admin, patient, researcher), break-glass with audit, minimum necessary
- [ ] Audit Log: every PHI access (read/write/export/print), immutable, tamper-evident, 6+ year retention
- [ ] Encryption: AES-256 at rest (customer-managed keys option), TLS 1.3 in transit, encrypted backups
- [ ] Consent: treatment, payment, operations, research, marketing; granular; revocation workflow
- [ ] Patient Rights: access (API/portal), amendment, accounting of disclosures, restriction requests
- [ ] De-identification: Safe Harbor / Expert Determination; re-identification risk assessment
- [ ] Breach Response: 60-day notification; risk assessment; mitigation; documentation
- [ ] Device Integration: HL7/FHIR (R4), device auth, data validation, error handling, audit
- [ ] Clinical Workflows: orders, results, notes, care plans, referrals, discharge, medication reconciliation
- [ ] Telehealth: E2E encrypted video, consent recording, note linkage, prescribing (eRx/PDMP)
- [ ] Backup/DR: RPO ≤ 1hr, RTO ≤ 4hr; encrypted; geographic separation; annual restore test

### Quality Gates
- HIPAA Security Risk Analysis (annual + material changes)
- Penetration test including PHI access paths
- BAAs reviewed annually; sub-processor monitoring
- Audit log completeness verification (sampling + automated checks)

---

## 6. Real Estate / Property / Rental

### Core Requirements
- [ ] Listings: MLS/feed ingestion, syndication, media (photos, 3D, video, floor plans), virtual tours
- [ ] Search: map-based, polygon draw, commute time, school zones, walk score, saved searches/alerts
- [ ] Applications: digital, e-sign, screening (credit, background, income), fee collection, decision workflow
- [ ] Leases: template engine, e-sign, addenda, rent schedule, concessions, renewal, rent control compliance
- [ ] Payments: rent (ACH/card/cash), late fees, partial payments, roommate splits, autopay, ledger
- [ ] Maintenance: tenant portal, triage, vendor dispatch, SLA tracking, photos, invoices, communication log
- [ ] Inspections: move-in/out, periodic, checklists, photos, signatures, deposit deduction workflow
- [ ] Accounting: owner statements, 1099-K, trust accounting, security deposit interest, tax docs
- [ ] Compliance: Fair Housing, FCRA (screening), state landlord-tenant, rent control, eviction moratorium tracking
- [ ] Investor Portal: portfolio performance, cap table, distributions, K-1, documents, voting

### Quality Gates
- Fair Housing test suite (no discriminatory filter/ranking)
- Payment ledger reconciliation (daily automated)
- Lease template version control + legal review trail
- Vendor insurance/license verification automation

---

## 7. Education / LMS / EdTech

### Core Requirements
- [ ] Course Authoring: modules, lessons, content types (video, SCORM, xAPI, PDF, embed), prerequisites, drip
- [ ] Student Experience: progress tracking, bookmarks, notes, certificates, transcripts, mobile offline sync
- [ ] Assessments: question banks, randomization, time limits, proctoring integration, grading rubrics, retakes
- [ ] Grades/Gradebook: weights, categories, standards alignment, export, parent/guardian view
- [ ] Enrollment: self-enroll, invite, cohort, waitlist, prerequisites, capacity, drop/withdraw workflow
- [ ] Compliance: FERPA (directory info, consent), COPPA (under 13), state student privacy laws, accessibility (WCAG 2.2 AA + Section 508)
- [ ] Integrations: LTI 1.3 Advantage, OneRoster, Clever, ClassLink, SIS sync (roster, grades, attendance)
- [ ] Analytics: engagement, mastery, at-risk, completion, cohort comparison, learning analytics dashboard
- [ ] Communication: announcements, discussions, messages, video conferencing embed, calendar
- [ ] Credentials: digital badges (Open Badges 3.0), verifiable credentials (W3C VC), blockchain-anchored option

### Quality Gates
- FERPA/COPPA compliance audit (annual)
- LTI conformance certification
- Accessibility audit per release (assistive tech testing with students)
- Offline sync conflict resolution tests

---

## 8. Travel / Booking / Hospitality

### Core Requirements
- [ ] Inventory: rates, availability, restrictions (min stay, closed to arrival/departure), allotments, channel manager sync
- [ ] Search: dates, guests, filters (amenities, policy, location), map, calendar heatmap, fare calendar
- [ ] Booking: guest details, special requests, upsells (insurance, transfers, activities), deposit/full pay, confirmation
- [ ] Payments: authorization at booking, capture per policy, split (deposit + balance), currency, local payment methods
- [ ] Cancellations/Modifications: policy engine, penalties, rebooking, refunds, travel credit, force majeure
- [ ] Check-in/Out: digital, keyless entry, ID verification, guest registration (legal), upsell at desk
- [ ] Housekeeping/Maintenance: status board, task assignment, inspection, lost & found, minibar
- [ ] Revenue Management: dynamic pricing, competitor tracking, demand forecast, channel optimization
- [ ] Loyalty: points, tiers, status match, redemption, partnership, expiration policy
- [ ] Reviews: post-stay, verified stay, response management, OTA syndication (TripAdvisor, Google, OTA)
- [ ] Compliance: PCI, GDPR (guest data), local tourism tax, registration, accessibility (ADA/EN 301 549)

### Quality Gates
- Overbooking prevention tests (concurrent booking simulation)
- Channel manager sync latency < 60s; conflict resolution
- Payment capture/release per policy automated tests
- Accessibility audit for booking flow (keyboard + screen reader)

---

## 9. Marketplace / Two-Sided Platform

### Core Requirements
- [ ] Supply Onboarding: KYC/KYB, verification, profile, catalog setup, payout setup, compliance docs
- [ ] Demand Discovery: search, filters, recommendations, saved searches, alerts, wishlists
- [ ] Matching: algorithm, ranking, relevance, diversity, business rules (exclusivity, territory, capacity)
- [ ] Transactions: escrow, milestone payments, platform fee, split, tax, dispute mediation, chargeback protection
- [ ] Communication: in-app messaging (no PII exchange pre-booking), file sharing, video call, translation
- [ ] Reviews: double-blind until both submit, response, flagging, moderation, fake detection
- [ ] Trust & Safety: identity verification, background checks, insurance, guarantees, fraud detection, content moderation
- [ ] Payouts: schedule, thresholds, methods (bank, card, wallet, crypto), tax forms (1099-K), FX
- [ ] Analytics: liquidity, fill rate, LTV/CAC per side, cohort retention, marketplace health dashboard
- [ ] Compliance: marketplace facilitator tax, consumer protection, worker classification, data protection

### Quality Gates
- Escrow state machine tests (all transitions, edge cases)
- Fraud simulation (synthetic identity, collusion, chargeback rings)
- Payout reconciliation (daily automated + monthly audit)
- Ranking algorithm bias/fairness audit

---

## 10. Developer Tools / API / Infra Product

### Core Requirements
- [ ] API Design: OpenAPI 3.1, versioning (URL/header), deprecation policy (12mo), changelog, SDKs (TS, Python, Go)
- [ ] Auth: API keys (scoped, rotatable, prefix-identifiable), OAuth 2.1/OIDC, JWT, mTLS option
- [ ] Rate Limits: tiered, headers (Retry-After, X-RateLimit-*), distributed, custom quotas
- [ ] Docs: interactive (try it), code samples, guides, concepts, migration guides, search, versioned
- [ ] Developer Portal: key management, usage analytics, logs, webhooks, team/org, support tickets
- [ ] Webhooks: signature verification, retry with backoff, dead letter, replay, ordering guarantees, filtering
- [ ] Observability: request logs (PII redacted), metrics (latency, errors, saturation), traces, alerts
- [ ] Sandbox: isolated, realistic data, resetable, no side effects, parity with prod (feature flags)
- [ ] SLA: uptime, latency percentiles, support response; status page; incident communication
- [ ] Compliance: SOC 2, data residency, GDPR DPA, HIPAA BAA (if applicable), export controls

### Quality Gates
- Contract testing (Pact/Schemathesis) for every API version
- SDK parity tests (all languages cover same surface)
- Load test at 10x expected peak; chaos testing dependencies
- Breaking change detection in CI (oasdiff / breaking)

---

## 11. Internal Tools / Admin Panels / Dashboards

### Core Requirements
- [ ] Auth: SSO only (SAML/OIDC), MFA, short sessions, IP allowlist option, break-glass with approval
- [ ] Authorization: fine-grained (resource, action, condition), approval workflows for sensitive actions
- [ ] Audit: every action (read/write/export), immutable, queryable, retention 7+ years, SIEM integration
- [ ] Data Access: read replicas, query limits, export approval, PII masking, column-level permissions
- [ ] Forms: validation, confirmation for destructive, bulk operations with preview, progress, rollback
- [ ] Tables: virtualized, server-side sort/filter/page, column visibility, export, saved views
- [ ] Real-time: WebSocket/SSE for live updates, presence, collaborative editing (CRDT/OT)
- [ ] Keyboard-first: command palette, shortcuts, focus management, no mouse-only workflows
- [ ] Feature Flags: per-user/team/environment, kill switches, gradual rollout, audit
- [ ] Extensibility: custom pages, webhooks, scripts, plugin API (sandboxed)

### Quality Gates
- Authorization matrix tests (every role × every resource × every action)
- Audit log completeness verification
- Performance: 10k+ rows table interaction < 100ms; dashboard load < 2s
- Accessibility: full keyboard operation mandatory

---

## 12. Mobile-First / PWA / Offline-Capable

### Core Requirements
- [ ] PWA: manifest, service worker (Workbox), install prompt, update notification, shortcuts
- [ ] Offline: read-only cache (static), write queue (IndexedDB + background sync), conflict resolution (last-write-wins / CRDT / server-wins)
- [ ] Sync: optimistic UI, queue indicator, retry/backoff, manual retry, conflict UI
- [ ] Performance: < 3s TTI on 3G; < 150KB JS gzipped; critical CSS inlined; image placeholders
- [ ] Touch: 48dp targets; swipe gestures; pull-to-refresh; haptic feedback; no hover-only
- [ ] Native Features: camera, geolocation, push notifications, contacts, calendar, biometrics, file system
- [ ] App Store: TWA / Capacitor / native wrapper; signing; privacy labels; review guidelines
- [ ] Updates: code push (Capacitor/CodePush) for non-native changes; native binary for native changes
- [ ] Analytics: offline event queue; user consent; minimal PII
- [ ] Testing: real devices (iOS/Android), network throttling, background/foreground, low storage, low battery

### Quality Gates
- Lighthouse PWA score ≥ 90
- Offline scenario tests (airplane mode, flaky network, background sync)
- Bundle size budget enforced per release
- Device farm regression (Firebase Test Lab / BrowserStack)

---

## 13. AI / LLM / Generative Product

### Core Requirements
- [ ] Model Governance: model cards, version pinning, eval dataset, drift monitoring, rollback capability
- [ ] Prompt Engineering: versioned prompts, few-shot examples, guardrails (input/output), eval harness
- [ ] Safety: content filter (input/output), PII detection/redaction, prompt injection defense, jailbreak testing
- [ ] Data: opt-out of training, data minimization, retention limits, no PII in training logs, synthetic data for eval
- [ ] Cost Control: token budgets per user/feature, caching (semantic), model routing (cheap→expensive), streaming
- [ ] UX: streaming responses, citations/sources, confidence indicators, regeneration, feedback (thumbs up/down), copy/export
- [ ] Evaluation: automated (golden set, regression), human (side-by-side, rubric), A/B testing, canary deployment
- [ ] Observability: latency, token usage, cost, error rates, safety triggers, user satisfaction, hallucination rate
- [ ] Compliance: AI Act (EU) risk classification, transparency obligations, copyright/training data, sector-specific

### Quality Gates
- Automated eval suite (accuracy, safety, style, format) on every model/prompt change
- Red-team / prompt injection test suite (CI gate)
- Cost regression test (token usage per feature ≤ baseline)
- Hallucination detection on golden set (threshold per use case)

---

## 14. Web3 / Crypto / Blockchain

### Core Requirements
- [ ] Wallet Connection: WC / EIP-6963 / SIWE; multi-chain; smart account (ERC-4337) support; hardware wallet
- [ ] Transactions: simulation (tenderly/alchemy), gas estimation, EIP-1559, sponsorship (paymaster), batch, cancel/speed-up
- [ ] Signing: clear human-readable messages (EIP-712), no blind signing, transaction preview, revocation
- [ ] Smart Contracts: audited, verified source, upgradeable (proxy) with timelock/multisig, pausable, emergency withdraw
- [ ] Indexing: subgraph / custom indexer; real-time events; historical queries; GraphQL/REST API
- [ ] Fiat On/Off Ramp: KYC/AML, partner integration, compliance, limits, geo-restrictions
- [ ] Tokenomics: vesting, staking, governance, airdrop, claims, snapshots, merkle proofs
- [ ] Security: reentrancy guards, access control, oracle manipulation resistance, MEV awareness, formal verification
- [ ] Compliance: travel rule, sanctions screening, KYC thresholds, tax reporting (1099-DA), regulatory licenses
- [ ] UX: chain abstraction, gasless (account abstraction), fiat denominated, recovery (social/guardian), onboarding

### Quality Gates
- Smart contract audit (2+ firms) + formal verification for core contracts
- Fuzzing / invariant testing (Echidna / Foundry) in CI
- Mainnet fork integration tests (Anvil / Hardhat)
- Incident response runbook (pause, upgrade, communicate, compensate)

---

## 15. Hardware / IoT / Embedded Companion App

### Core Requirements
- [ ] Device Provisioning: BLE/QR/NFC/Thread/Matter; ownership transfer; factory reset; claimed/unclaimed states
- [ ] Firmware OTA: signed, staged rollout (canary → progressive), rollback, delta updates, integrity verification
- [ ] Local Control: local API (mDNS/SSDP), offline operation, LAN-only mode, no cloud dependency for core functions
- [ ] Cloud Sync: MQTT/WebSocket, device shadow, desired/reported state, conflict resolution, event history
- [ ] Telemetry: structured logs, metrics, crash reports, privacy-controlled, user consent, retention
- [ ] Integrations: Home Assistant, Apple HomeKit, Google Home, Alexa, Matter, IFTTT, webhooks
- [ ] Security: device identity (X.509/TPM), mutual TLS, certificate rotation, secure element, threat model per device
- [ ] Compliance: FCC/CE/UKCA, radio certs, RoHS, REACH, WEEE, GDPR (device personal data), cybersecurity labeling
- [ ] Support: remote diagnostics, guided troubleshooting, logs export, factory reset protection, warranty tracking
- [ ] App: iOS/Android (native or Capacitor), background BLE, push for alerts, offline cache, accessibility

### Quality Gates
- Hardware-in-loop tests (real devices in CI farm)
- OTA rollout simulation (10k devices, staged, rollback trigger)
- Local control latency < 100ms LAN; cloud sync < 500ms
- Security penetration test (device + app + cloud)

---

## 16. Government / Civic / Public Sector

### Core Requirements
- [ ] Accessibility: WCAG 2.2 AA mandatory (Section 508 / EN 301 549); VPAT/ACR published
- [ ] Plain Language: all content ≤ 8th grade reading level; multilingual (statutory languages)
- [ ] Identity: login.gov / ID.me / national eID; LOA3; step-up for sensitive; no social login
- [ ] Forms: XForms / USWDS patterns; validation; save/resume; prefilling from authoritative sources; e-sign (ESIGN/UETA)
- [ ] Case Management: workflow, SLA, assignments, correspondence, documents, appeals, FOIA/records request
- [ ] Payments: pay.gov / agency gateway; ACH/card; fee waivers; receipts; reconciliation
- [ ] Data: open data (machine-readable, metadata, API, license); PII minimization; FISMA moderate/high; FedRAMP
- [ ] Audit: every action logged; NARA retention schedules; inspector general access; congressional response
- [ ] Emergency: continuity of operations (COOP); degraded mode; offline forms; surge capacity
- [ ] Vendor: FAR/DFARS clauses; CMMC; supply chain risk; SBOM; zero trust architecture

### Quality Gates
- Accessibility conformance testing (automated + manual with assistive tech users)
- FISMA/FedRAMP control implementation evidence
- Plain language review (subject matter expert + usability testing)
- Load test for surge scenarios (disaster, deadline day)

---

## 17. Nonprofit / Fundraising / Advocacy

### Core Requirements
- [ ] Donations: one-time/recurring, tribute/memorial, donor-advised fund, stock/crypto, matching gifts, receipts (IRS compliant)
- [ ] Fundraising: campaigns, peer-to-peer, events, ticketing, auctions, sponsorships, grants management
- [ ] CRM: constituent 360, households, relationships, wealth screening, engagement scoring, segmentation
- [ ] Communication: email (deliverability, segmentation, automation), SMS, direct mail, social, personalized video
- [ ] Advocacy: action alerts, petition, click-to-call, legislator lookup, story collection, coalition management
- [ ] Volunteer: recruitment, scheduling, hours tracking, training, background checks, recognition, impact reporting
- [ ] Compliance: 501(c)(3) public disclosure (990), state charitable solicitation registration, PCI, donor privacy
- [ ] Finance: fund accounting, grant tracking, restricted/unrestricted, allocation, audit trail, board reporting
- [ ] Transparency: impact dashboard, annual report, charity navigator/guidestar profile, donor trust signals
- [ ] Accessibility: WCAG 2.2 AA (donors/volunteers include elderly/disabled); multilingual

### Quality Gates
- Donation flow conversion funnel test (A/B continuous)
- Email deliverability monitoring (SPF/DKIM/DMARC, inbox placement)
- 990/state registration calendar automation
- Accessibility audit (high donor age demographic = larger text, higher contrast)

---

## Universal Baseline (All Product Types)

Every product must also satisfy:
- [ ] Security Baseline (15-point checklist + threat model) — `security-baseline.md`
- [ ] Accessibility (WCAG 2.2 AA) — `accessibility.md`
- [ ] Testing & QA (8 quality gates) — `testing-and-qa.md`
- [ ] SEO & Performance (Core Web Vitals) — `seo-and-performance.md`
- [ ] Privacy & Legal (GDPR/CCPA/sector) — `privacy-and-legal.md`
- [ ] Error Handling (RFC 7807) — `error-handling.md`
- [ ] Deployment & Operations — `deployment-and-operations.md`

## Checklist Usage Protocol

1. **Identify** primary product type (select one; if hybrid, use primary + relevant sections from secondary)
2. **Copy** the checklist into your project tracking tool (GitHub Issues, Linear, Notion)
3. **Assign** each item an owner, due date, and verification method
4. **Gate** — No release to production until all mandatory items are ✅ verified
5. **Review** — Quarterly checklist review with product/engineering/security leads
6. **Evolve** — Add product-specific items discovered during development; contribute back to skill