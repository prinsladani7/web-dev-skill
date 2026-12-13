# Backend and API Engineering Standards

## Backend Organization

- Organize code around domain/use cases, transport/API, persistence, and external integrations.
- Keep business rules out of UI components and route handlers when they grow complex.
- Validate every request at the server boundary using schemas; enforce authentication, authorization, rate limits, payload size and business invariants.
- Define API contracts (OpenAPI for REST or equivalent schema for GraphQL/RPC). Specify authentication, errors, pagination, filtering, idempotency, versioning and rate-limit behavior.
- Use consistent status codes and response envelopes. Avoid exposing database column names, stack traces or internal topology.

## Database Practices

- Use parameterized queries or safe ORM query APIs. Avoid dynamic SQL assembled from untrusted strings.
- Use explicit transactions and database constraints for money, inventory, seats, booking slots, role changes and other race-sensitive workflows.
- Keep outbound HTTP calls bounded by connection/read timeouts, response-size caps, allowlisted destinations where possible, and retry rules.
- Use background workers for slow tasks. Add idempotency, retry ceilings, dead-letter handling and visibility into job status.
- Keep controllers thin and services testable. Use dependency injection or clear interfaces for external services.

## Data and Database Practices

- Use relational stores for transactions and relationships unless requirements demonstrate a better fit. Define primary keys, foreign keys, unique constraints, checks, indexes and deletion behavior intentionally.
- Normalize transactional data enough to avoid update anomalies; denormalize only for measured read requirements and keep derived data reconcilable.
- Create versioned, repeatable migrations. Test upgrades from realistic prior schema versions and plan backwards-compatible expand/migrate/contract sequences for low-downtime release.
- Classify sensitive columns; minimize storage; encrypt sensitive data where the threat model requires application-level encryption; protect keys separately from data.
- Use tenant IDs and ownership checks as first-class domain boundaries. Never infer tenant identity from a user-editable request field without verifying membership.
- Define retention, archival, deletion, export, legal hold and backup expiration rules. Backups are not a substitute for deletion workflows.

## Authentication and Authorization Design

| Concern | Required Behavior |
|---------|-------------------|
| Authentication | Use a mature provider/library; validate issuer, audience, signature, expiry, nonce/state and redirect URIs as relevant |
| Session | Secure, HttpOnly, SameSite cookies where appropriate; rotate after login/privilege changes; expire idle and absolute sessions; revoke on logout/compromise |
| Password Storage | Use a maintained password-hashing library with Argon2id or a reviewed alternative; unique salts; tune work factors; never encrypt or store plaintext passwords |
| MFA | Require or strongly encourage MFA for admins and high-risk actions; prefer phishing-resistant passkeys/security keys where available |
| Authorization | RBAC/ABAC/policy checks on every protected server operation; least privilege; deny by default |
| Object Ownership | Check tenant, owner, relationship and state on every resource read/write; unguessable IDs are not access control |
| Admin Access | Separate admin capabilities; MFA; audit privileged actions; step-up authentication for high-impact changes |
| Recovery | Single-use, expiring reset tokens; uniform responses to avoid account enumeration; notify users about sensitive changes |

## Payments, Notifications and Integrations

- Use a hosted/tokenized payment provider. Never store raw card security codes or log payment credentials.
- Confirm the appropriate PCI DSS scope with the acquirer/provider and qualified assessor.
- Use payment provider webhooks as authoritative asynchronous events; verify signature against the exact request body, check timestamp/replay window, deduplicate event IDs, and make handlers idempotent.
- Use an explicit payment state machine: created, requires action, authorized, captured, failed, refunded, disputed.
- Never trust a client payment success redirect as proof of payment.
- Use transactional email/SMS providers with domain authentication (SPF/DKIM/DMARC as appropriate), unsubscribe for marketing, and separate transactional from promotional messaging.
- Protect third-party API credentials; scope them minimally; rotate; record provider version; set timeouts; limit response parsing; treat API data as untrusted.
- For queues, design at-least-once delivery safely: idempotent consumer, deduplication, bounded retries, dead-letter queue and operator replay controls.

## API Contract Template

```
Endpoint / method / version:
Purpose and owner:
Authentication / authorization scope:
Request schema and validation constraints:
Allowed query / sort / filter properties:
Success response schema:
Error codes and safe messages:
Pagination / size limits / rate limits:
Idempotency / retry semantics:
Data classification / audit events:
Deprecation and compatibility policy:
```