# Data and Migrations Standards

## Data Model & Privacy Map Template

| Field | Purpose | Classification | Source | Access Roles | Recipients | Retention / Delete | Region |
|-------|---------|----------------|--------|--------------|------------|---------------------|--------|
| user_email | Account contact | Personal | User | Owner / authorized support | Email provider | While account active + policy | Region / provider |
| payment_ref | Payment reconciliation | Financial metadata | Payment provider | Finance service | Payment provider | Legal/business schedule | Region / provider |
| upload_object | User document | Potentially sensitive | User | Owner / designated staff | Storage / scanner | User policy / legal hold | Region / provider |

## Migration Standards

- **Versioned, Repeatable**: Create versioned, repeatable migrations with clear up/down paths.
- **Test Upgrades**: Test upgrades from realistic prior schema versions.
- **Low-Downtime Strategy**: Plan backwards-compatible expand/migrate/contract sequences for low-downtime release.
- **Expand Phase**: Add new columns/tables without removing old ones.
- **Migrate Phase**: Backfill data, switch reads to new structure.
- **Contract Phase**: Remove old columns/tables after verification.

## Database Constraints & Indexing

- Define primary keys, foreign keys, unique constraints, check constraints, and indexes intentionally.
- Use explicit transactions for race-sensitive workflows (money, inventory, seats, booking slots, role changes).
- Set deletion behavior (CASCADE, SET NULL, RESTRICT) per relationship.
- Monitor N+1 query behavior and slow queries; optimize indexes accordingly.

## Sensitive Data Handling

- **Classification**: Classify sensitive columns (PII, financial, health, credentials, children's data).
- **Minimization**: Minimize storage; collect only what is needed for identified purpose.
- **Encryption**: Encrypt sensitive data where the threat model requires application-level encryption.
- **Key Management**: Protect keys separately from data; use managed KMS where available.
- **Tokenization**: Use tokenization for payment data; never store raw card security codes.

## Tenant Isolation

- Use tenant IDs and ownership checks as first-class domain boundaries.
- Never infer tenant identity from a user-editable request field without verifying membership.
- Include tenant identity in cache keys, queue payloads, logs, and exports.
- Test cross-tenant reads/writes/search/storage/notifications/background jobs.

## Retention & Deletion

- Define retention schedules per data category and legal requirement.
- Support correction/deletion workflows (data subject rights).
- Handle processor copies and backup lifecycle transparently.
- Implement retention scheduler that deletes or anonymizes data per policy.
- Legal holds must be explicit and limited.
- Backups are not a substitute for deletion workflows.

## Backup & Restore

- Define RPO (maximum tolerable data loss) and RTO (maximum time to restore) with product owners.
- Back up database and user files; include configuration and infrastructure state where required.
- Encrypt backups; restrict access; isolate credentials and accounts; use immutable or protected copies for ransomware resilience.
- Document point-in-time restore and application consistency steps.
- Test restore at defined intervals; measure actual RPO/RTO and record evidence.
- Define retention and secure disposal for backups; align with legal retention and deletion obligations.