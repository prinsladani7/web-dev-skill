# Data Model & Privacy Map: Team Workspace Collaboration Platform

## Overview
- **Feature**: Team Workspace (real-time docs, tasks, chat, files)
- **Owner**: Platform Engineering
- **Date**: 2024-01-15
- **Version**: 1.0
- **Classification**: Internal — Contains data inventory for DPIA/GDPR Art. 30

---

## 1. Entity Relationship Diagram

```
┌─────────────────┐       ┌──────────────────┐       ┌─────────────────┐
│   workspaces    │       │ workspace_members│       │    profiles     │
├─────────────────┤       ├──────────────────┤       ├─────────────────┤
│ id (PK)         │◄──────│ workspace_id (FK)│       │ id (PK, FK→auth)│
│ name            │       │ user_id (FK)     │       │ full_name       │
│ slug (UQ)       │       │ role             │       │ avatar_url      │
│ description     │       │ invited_by (FK)  │       │ email           │
│ owner_id (FK)   │       │ joined_at        │       │ locale          │
│ plan            │       └──────────────────┘       │ timezone        │
│ settings (JSONB)│                                  └────────┬────────┘
│ created_at      │                                           │
│ updated_at      │                                           │
└────────┬────────┘                                           │
         │                                                    │
         │ ┌──────────────────────────────────────────────────┘
         │ │
         ▼ ▼
┌─────────────────┐       ┌──────────────────┐       ┌─────────────────┐
│   documents     │       │      tasks       │       │    comments     │
├─────────────────┤       ├──────────────────┤       ├─────────────────┤
│ id (PK)         │       │ id (PK)          │       │ id (PK)         │
│ workspace_id(FK)│       │ workspace_id(FK) │       │ workspace_id(FK)│
│ title           │       │ board_id (FK)    │       │ author_id (FK)  │
│ content (JSONB) │       │ title            │       │ content         │
│ owner_id (FK)   │       │ description      │       │ parent_id (FK)  │
│ parent_id (FK)  │       │ status           │       │ document_id(FK) │
│ is_folder       │       │ priority         │       │ task_id (FK)    │
│ position        │       │ assignee_ids[]   │       │ block_id        │
│ version         │       │ reporter_id (FK) │       │ selection (JSONB)│
│ yjs_state (bytea)│      │ due_date         │       │ resolved        │
│ created_at      │       │ tags[]           │       │ resolved_by(FK) │
│ updated_at      │       │ position         │       │ resolved_at     │
│ last_edited_by  │       │ created_at       │       │ created_at      │
└─────────────────┘       │ updated_at       │       │ updated_at      │
                          │ completed_at     │       └─────────────────┘
                          └────────┬─────────┘
                                   │
                                   ▼
                          ┌──────────────────┐
                          │    task_boards   │
                          ├──────────────────┤
                          │ id (PK)          │
                          │ workspace_id(FK) │
                          │ name             │
                          │ columns (JSONB)  │
                          │ created_at       │
                          │ updated_at       │
                          └──────────────────┘
```

---

## 2. Table Definitions

### 2.1 workspaces
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Unique workspace identifier | No | Account life + 30d |
| name | varchar(100) | NOT NULL | Workspace display name | No | Account life + 30d |
| slug | varchar(50) | NOT NULL, UNIQUE, CHECK (^[a-z0-9-]+$) | URL-safe identifier | No | Account life + 30d |
| description | varchar(500) | NULLABLE | Workspace description | No | Account life + 30d |
| owner_id | uuid | NOT NULL, FK→profiles.id | Workspace owner | Indirect | Account life + 30d |
| plan | varchar(20) | NOT NULL, DEFAULT 'free', CHECK IN (free,pro,enterprise) | Subscription tier | No | Account life + 30d |
| settings | jsonb | DEFAULT '{}' | Workspace settings (allow_public_sharing, require_mfa, etc.) | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update timestamp | No | Account life + 30d |

**Indexes**: `unique (slug)`, `idx_workspaces_owner (owner_id)`
**RLS**: Enabled. Policies: `workspace_member_select`, `workspace_owner_update`, `workspace_owner_delete`

---

### 2.2 workspace_members
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Membership record ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| user_id | uuid | NOT NULL, FK→profiles.id ON DELETE CASCADE | User reference | Indirect | Account life + 30d |
| role | varchar(20) | NOT NULL, CHECK IN (owner,admin,member,viewer) | Access level | No | Account life + 30d |
| invited_by | uuid | FK→profiles.id | Inviter reference | Indirect | Account life + 30d |
| joined_at | timestamptz | NOT NULL, DEFAULT now() | Join timestamp | No | Account life + 30d |

**Indexes**: `unique (workspace_id, user_id)`, `idx_members_user (user_id)`, `idx_members_workspace (workspace_id)`
**RLS**: Enabled. Policies: `member_self_select`, `workspace_admin_manage`, `owner_full`

---

### 2.3 profiles (extends auth.users)
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, FK→auth.users.id ON DELETE CASCADE | User ID (matches auth) | Direct | Account life + 30d |
| full_name | varchar(100) | NULLABLE | Display name | Direct | Account life + 30d |
| avatar_url | text | NULLABLE | Profile image URL | Direct | Account life + 30d |
| email | varchar(255) | NOT NULL | Email address (mirrored from auth) | Direct | Account life + 30d |
| locale | varchar(10) | DEFAULT 'en' | Preferred locale | No | Account life + 30d |
| timezone | varchar(50) | DEFAULT 'UTC' | User timezone | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Profile creation | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update | No | Account life + 30d |

**Indexes**: `idx_profiles_email (email)`
**RLS**: Enabled. Policies: `profile_self_select`, `profile_self_update`, `workspace_member_select`

---

### 2.4 documents
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Document ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| title | varchar(200) | NOT NULL | Document title | No | Account life + 30d |
| content | jsonb | NULLABLE | ProseMirror JSON content | Potentially | Account life + 30d |
| owner_id | uuid | NOT NULL, FK→profiles.id | Document creator | Indirect | Account life + 30d |
| parent_id | uuid | FK→documents.id ON DELETE SET NULL | Parent folder/document | No | Account life + 30d |
| is_folder | boolean | DEFAULT false | Folder vs document flag | No | Account life + 30d |
| position | integer | DEFAULT 0 | Sort order | No | Account life + 30d |
| version | integer | NOT NULL DEFAULT 1 | Optimistic lock version | No | Account life + 30d |
| yjs_state | bytea | NULLABLE | Yjs binary document state | Potentially | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update timestamp | No | Account life + 30d |
| last_edited_by | uuid | FK→profiles.id | Last editor | Indirect | Account life + 30d |
| deleted_at | timestamptz | NULLABLE | Soft delete timestamp | No | 30d after delete |

**Indexes**: `idx_docs_workspace (workspace_id)`, `idx_docs_parent (parent_id)`, `idx_docs_owner (owner_id)`, `idx_docs_updated (updated_at DESC)`
**RLS**: Enabled. Policies: `doc_workspace_member_select`, `doc_editor_update`, `doc_owner_delete`

---

### 2.5 tasks
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Task ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| board_id | uuid | NOT NULL, FK→task_boards.id ON DELETE CASCADE | Board reference | No | Account life + 30d |
| title | varchar(500) | NOT NULL | Task title | No | Account life + 30d |
| description | text | NULLABLE | Task description | Potentially | Account life + 30d |
| status | varchar(20) | NOT NULL, DEFAULT 'backlog', CHECK IN (backlog,todo,in_progress,in_review,done) | Task status | No | Account life + 30d |
| priority | varchar(10) | NOT NULL, DEFAULT 'medium', CHECK IN (low,medium,high,urgent) | Priority level | No | Account life + 30d |
| assignee_ids | uuid[] | DEFAULT '{}' | Assigned users | Indirect | Account life + 30d |
| reporter_id | uuid | NOT NULL, FK→profiles.id | Task creator | Indirect | Account life + 30d |
| due_date | timestamptz | NULLABLE | Due date | No | Account life + 30d |
| start_date | timestamptz | NULLABLE | Start date | No | Account life + 30d |
| estimated_hours | numeric(6,2) | NULLABLE, CHECK >= 0 | Time estimate | No | Account life + 30d |
| actual_hours | numeric(6,2) | NULLABLE, CHECK >= 0 | Time spent | No | Account life + 30d |
| tags | text[] | DEFAULT '{}' | Custom tags | No | Account life + 30d |
| custom_fields | jsonb | DEFAULT '{}' | Extensible fields | Potentially | Account life + 30d |
| depends_on | uuid[] | DEFAULT '{}' | Dependency task IDs | No | Account life + 30d |
| position | integer | DEFAULT 0 | Sort order within column | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update timestamp | No | Account life + 30d |
| completed_at | timestamptz | NULLABLE | Completion timestamp | No | Account life + 30d |
| deleted_at | timestamptz | NULLABLE | Soft delete timestamp | No | 30d after delete |

**Indexes**: `idx_tasks_workspace (workspace_id)`, `idx_tasks_board (board_id)`, `idx_tasks_assignee (assignee_ids)`, `idx_tasks_status (status)`, `idx_tasks_updated (updated_at DESC)`
**RLS**: Enabled. Policies: `task_workspace_member_select`, `task_assignee_update`, `task_reporter_delete`

---

### 2.6 task_boards
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Board ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| name | varchar(100) | NOT NULL | Board name | No | Account life + 30d |
| columns | jsonb | NOT NULL | Column definitions (id, name, status, position, wip_limit) | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update timestamp | No | Account life + 30d |

**Indexes**: `idx_boards_workspace (workspace_id)`
**RLS**: Enabled. Policies: `board_workspace_member_select`, `board_admin_update`

---

### 2.7 comments
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Comment ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| author_id | uuid | NOT NULL, FK→profiles.id | Comment author | Indirect | Account life + 30d |
| content | text | NOT NULL | Comment text (max 10k chars) | Potentially | Account life + 30d |
| parent_id | uuid | FK→comments.id ON DELETE CASCADE | Parent comment (thread) | No | Account life + 30d |
| document_id | uuid | FK→documents.id ON DELETE CASCADE | Associated document | No | Account life + 30d |
| task_id | uuid | FK→tasks.id ON DELETE CASCADE | Associated task | No | Account life + 30d |
| block_id | varchar(100) | NULLABLE | ProseMirror block ID for inline | No | Account life + 30d |
| selection | jsonb | NULLABLE | Text selection {from, to} | No | Account life + 30d |
| resolved | boolean | DEFAULT false | Thread resolved | No | Account life + 30d |
| resolved_by | uuid | FK→profiles.id | Resolver | Indirect | Account life + 30d |
| resolved_at | timestamptz | NULLABLE | Resolution timestamp | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | Account life + 30d |
| updated_at | timestamptz | NOT NULL, DEFAULT now() | Last update timestamp | No | Account life + 30d |
| deleted_at | timestamptz | NULLABLE | Soft delete timestamp | No | 30d after delete |

**Indexes**: `idx_comments_workspace (workspace_id)`, `idx_comments_doc (document_id)`, `idx_comments_task (task_id)`, `idx_comments_thread (parent_id)`, `idx_comments_author (author_id)`
**RLS**: Enabled. Policies: `comment_workspace_member_select`, `comment_author_update`, `comment_author_delete`

---

### 2.8 files
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | File ID | No | Account life + 30d |
| workspace_id | uuid | NOT NULL, FK→workspaces.id ON DELETE CASCADE | Workspace reference | No | Account life + 30d |
| name | varchar(255) | NOT NULL | Original filename | Potentially | Account life + 30d |
| mime_type | varchar(100) | NOT NULL | MIME type | No | Account life + 30d |
| size | bigint | NOT NULL, CHECK BETWEEN 1 AND 52428800 | Size in bytes (max 50MB) | No | Account life + 30d |
| uploaded_by | uuid | NOT NULL, FK→profiles.id | Uploader | Indirect | Account life + 30d |
| document_id | uuid | FK→documents.id ON DELETE SET NULL | Associated document | No | Account life + 30d |
| task_id | uuid | FK→tasks.id ON DELETE SET NULL | Associated task | No | Account life + 30d |
| storage_path | text | NOT NULL | S3 object path | No | Account life + 30d |
| status | varchar(20) | NOT NULL, DEFAULT 'uploading', CHECK IN (uploading,scanning,ready,quarantined,failed) | Processing status | No | Account life + 30d |
| scan_result | varchar(20) | NULLABLE, CHECK IN (clean,infected,pending) | Virus scan result | No | Account life + 30d |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Upload timestamp | No | Account life + 30d |
| deleted_at | timestamptz | NULLABLE | Soft delete timestamp | No | 30d after delete |

**Indexes**: `idx_files_workspace (workspace_id)`, `idx_files_doc (document_id)`, `idx_files_task (task_id)`, `idx_files_uploader (uploaded_by)`, `idx_files_status (status)`
**RLS**: Enabled. Policies: `file_workspace_member_select`, `file_uploader_delete`

---

### 2.9 notifications
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | uuid | PK, default gen_random_uuid() | Notification ID | No | 90 days |
| user_id | uuid | NOT NULL, FK→profiles.id ON DELETE CASCADE | Recipient | Indirect | 90 days |
| type | varchar(30) | NOT NULL, CHECK IN (mention,comment,task_assigned,task_updated,document_shared,invitation) | Notification type | No | 90 days |
| title | varchar(200) | NOT NULL | Notification title | No | 90 days |
| body | text | NOT NULL | Notification body | Potentially | 90 days |
| data | jsonb | DEFAULT '{}' | Associated entity IDs | No | 90 days |
| read | boolean | DEFAULT false | Read status | No | 90 days |
| read_at | timestamptz | NULLABLE | Read timestamp | No | 90 days |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Creation timestamp | No | 90 days |

**Indexes**: `idx_notifications_user (user_id, read, created_at DESC)`
**RLS**: Enabled. Policies: `notification_self_select`, `notification_self_update`

---

### 2.10 audit_logs
| Column | Type | Constraints | Description | PII | Retention |
|--------|------|-------------|-------------|-----|-----------|
| id | bigserial | PK | Log entry ID | No | 7 years |
| workspace_id | uuid | FK→workspaces.id ON DELETE SET NULL | Workspace context | No | 7 years |
| user_id | uuid | FK→profiles.id ON DELETE SET NULL | Actor | Indirect | 7 years |
| action | varchar(50) | NOT NULL | Action type (create,update,delete,login,invite,etc.) | No | 7 years |
| resource_type | varchar(30) | NOT NULL | Resource type (workspace,document,task,comment,file,member) | No | 7 years |
| resource_id | uuid | NULLABLE | Resource ID | No | 7 years |
| metadata | jsonb | DEFAULT '{}' | Additional context (old/new values, IP, UA) | Potentially | 7 years |
| ip_address | inet | NULLABLE | Client IP | Direct | 7 years |
| user_agent | text | NULLABLE | Client user agent | No | 7 years |
| created_at | timestamptz | NOT NULL, DEFAULT now() | Event timestamp | No | 7 years |

**Indexes**: `idx_audit_workspace (workspace_id, created_at DESC)`, `idx_audit_user (user_id, created_at DESC)`, `idx_audit_resource (resource_type, resource_id)`
**RLS**: Enabled. Policies: `audit_workspace_admin_select`, `audit_platform_admin_select` (break-glass)
**Special**: Append-only (no UPDATE/DELETE policies), pg_audit extension enabled

---

## 3. Privacy Data Map (GDPR Art. 30 / DPIA)

### 3.1 Personal Data Inventory
| Data Element | Source | Legal Basis | Purpose | Controller | Processor | Location | Retention | Data Subject Rights |
|--------------|--------|-------------|---------|------------|-----------|----------|-----------|---------------------|
| Email | Auth signup | Contract (Art 6.1.b) | Authentication, notifications | Us | Supabase (Auth) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| Full Name | Profile | Contract | Display, collaboration | Us | Supabase (DB) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| Avatar URL | Profile/OAuth | Contract | Identification | Us | Supabase (Storage) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| IP Address | Request headers | Legitimate Interest (Art 6.1.f) | Security, analytics, fraud prevention | Us | Vercel, Supabase | EU/US | 7 years (audit) | Access, Restrict |
| User Agent | Request headers | Legitimate Interest | Analytics, debugging | Us | Vercel | EU/US | 7 years (audit) | Access |
| Document Content | User input | Contract | Service provision | Us | Supabase (DB) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| Task/Comment Content | User input | Contract | Service provision | Us | Supabase (DB) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| File Metadata | User upload | Contract | Service provision | Us | Supabase (Storage) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| File Content | User upload | Contract | Service provision | Us | Supabase (Storage) | EU/US | Account + 30d | Access, Rectify, Erase, Port |
| Presence Data | Realtime | Contract | Collaboration features | Us | Supabase (Realtime) | EU/US | Session only | Access, Rectify |
| Analytics Events | Client SDK | Consent (Art 6.1.a) / Legitimate Interest | Product improvement | Us | PostHog | EU/US | 13 months | Access, Erase, Object |
| Payment Data | Stripe.js | Contract | Billing | Us | Stripe | EU/US | Per Stripe/PCI | Access, Rectify, Erase (Stripe) |

### 3.2 Special Category Data
**None collected** — No health, biometric, racial, political, religious, or sexual orientation data.

### 3.3 Data Flows to Third Parties
| Processor | Purpose | Data Categories | DPA Signed | Safeguards | Subprocessors |
|-----------|---------|-----------------|------------|------------|---------------|
| Supabase | Auth, DB, Realtime, Storage | All user data | Yes | EU SCC, SOC2, ISO27001 | AWS (hosting) |
| Vercel | Frontend hosting, Edge functions | IP, UA, analytics | Yes | EU SCC, SOC2 | AWS (hosting) |
| Resend | Transactional email | Email, name | Yes | EU SCC, SOC2 | AWS (hosting) |
| Stripe | Payments | Payment tokens (no PAN) | Yes | PCI DSS Level 1 | None material |
| Slack/Discord | Notifications (opt-in) | Workspace events | User-controlled | OAuth scopes | N/A |
| PostHog | Analytics (opt-out) | Anonymized events | Yes | EU SCC, SOC2 | AWS (hosting) |

### 3.4 International Transfers
- **Supabase**: EU region (Frankfurt) — no transfer
- **Vercel**: EU region (Frankfurt) — no transfer
- **Resend**: EU region — no transfer
- **Stripe**: EU entity (Stripe Technology Europe Ltd) — no transfer
- **PostHog**: EU cloud option — no transfer

---

## 4. Data Subject Rights Implementation

| Right | Implementation | API / Process | SLA |
|-------|----------------|---------------|-----|
| Access (Art 15) | `/api/v1/privacy/export` — generates JSON with all user data | Self-service + admin | 30 days |
| Rectification (Art 16) | Profile update API; content edit via normal APIs | Self-service | Immediate |
| Erasure (Art 17) | `/api/v1/privacy/delete-account` — cascades soft delete, queues hard delete | Self-service + verification | 30 days |
| Restriction (Art 18) | Account suspension flag; stops processing | Admin only | Immediate |
| Portability (Art 20) | Same as Access — machine-readable JSON | Self-service | 30 days |
| Objection (Art 21) | Analytics opt-out flag; marketing opt-out | Self-service | Immediate |
| Automated Decision Making (Art 22) | None — no automated decisions with legal effect | N/A | N/A |

---

## 5. Retention & Deletion Schedule

| Data Category | Retention Period | Deletion Method | Verification |
|---------------|------------------|-----------------|--------------|
| Account data (profile, workspaces, docs, tasks, comments, files) | Account life + 30 days grace | Soft delete → nightly job hard deletes after 30d | Monthly audit query |
| Audit logs | 7 years (legal/compliance) | Partition by year; drop partitions | Quarterly verification |
| Notifications | 90 days | TTL-based deletion (pg_cron) | Automated |
| Analytics events | 13 months | PostHog auto-expiry | PostHog dashboard |
| Backups (PITR) | 7 days (Supabase) | Supabase managed | Supabase SLA |
| Email logs (Resend) | 30 days | Resend managed | Resend dashboard |

---

## 6. Security Controls per Data Category

| Data Category | Encryption at Rest | Encryption in Transit | Access Control | Monitoring |
|---------------|-------------------|----------------------|----------------|------------|
| PII (email, name, avatar) | AES-256 (Supabase managed) | TLS 1.3 | RLS + RBAC | Audit log all access |
| Content (docs, tasks, comments) | AES-256 | TLS 1.3 | RLS (workspace-scoped) | Audit log mutations |
| Files (metadata + content) | AES-256 (S3) | TLS 1.3 | Signed URLs (1hr TTL) | Virus scan + access log |
| Auth tokens | bcrypt (passwords), JWT (RS256) | TLS 1.3 | HttpOnly Secure cookies | Failed login alerting |
| Audit logs | AES-256 | TLS 1.3 | Append-only, admin-only read | Immutable, integrity check |
| Analytics | Pseudonymized | TLS 1.3 | PostHog RBAC | No PII in events |

---

## 7. DPIA Summary (Real-time Collaboration)

| Aspect | Assessment |
|--------|------------|
| **Processing Nature** | Real-time document editing, presence (cursors, selections) |
| **Scope** | Workspace members only (max 500) |
| **Necessity** | Core feature — cannot provide service without |
| **Proportionality** | Minimal data: user ID, name, avatar, cursor position; no content in presence |
| **Risks Identified** | Presence data could reveal activity patterns; cursor positions leak content structure |
| **Mitigations** | Presence scoped to workspace members; user can disable presence; no PII in presence payload; 30fps throttle |
| **Residual Risk** | Low — standard collaborative editing pattern |
| **Approval** | DPIA completed 2024-01-10, approved by Privacy Officer |

---

## 8. Migration History

| Migration | Description | Type | Rollback |
|-----------|-------------|------|----------|
| `20240115_create_workspace_schema.sql` | Initial workspace, member, profile tables | Expand-only | `DROP TABLE ... CASCADE` |
| `20240115_create_document_schema.sql` | Documents with Yjs state | Expand-only | `DROP TABLE documents CASCADE` |
| `20240115_create_task_schema.sql` | Tasks, boards, columns | Expand-only | `DROP TABLE tasks, task_boards CASCADE` |
| `20240115_create_comment_schema.sql` | Threaded comments | Expand-only | `DROP TABLE comments CASCADE` |
| `20240115_create_file_schema.sql` | File metadata | Expand-only | `DROP TABLE files CASCADE` |
| `20240115_create_notification_schema.sql` | Notifications | Expand-only | `DROP TABLE notifications CASCADE` |
| `20240115_create_audit_schema.sql` | Audit logs (append-only) | Expand-only | `DROP TABLE audit_logs CASCADE` |
| `20240120_add_rls_policies.sql` | All RLS policies | Data migration | `DROP POLICY ...` |
| `20240125_add_indexes.sql` | Performance indexes | Expand-only | `DROP INDEX ...` |

---

## 9. Backup & Recovery

| Aspect | Configuration |
|--------|---------------|
| **PITR** | Enabled (7 days retention) |
| **Backup Frequency** | Continuous (WAL archiving) |
| **RTO** | 15 minutes (Supabase managed) |
| **RPO** | 1 minute |
| **Restore Test** | Monthly automated test via `supabase restore --pitr` |
| **Cross-region** | Not configured (single region EU) — evaluate for DR |

---

## 10. Tenant Isolation (Multi-tenancy)

| Layer | Mechanism |
|-------|-----------|
| **Database** | Row Level Security on all tenant-scoped tables (`workspace_id` = current workspace) |
| **Application** | Middleware extracts `workspace_id` from JWT claims; validates membership |
| **Realtime** | Supabase Realtime row-level subscriptions with `filter: workspace_id=eq.<id>` |
| **Storage** | Signed URLs scoped to workspace; path prefix `workspace_id/` |
| **Search** | PostgreSQL full-text with `workspace_id` filter in all queries |
| **Analytics** | Workspace ID attached to all events; no cross-workspace queries |

---

*Template from: `references/templates.md` — Data Model/Privacy Map Template*
*Related: PRD (sample-prd.md), Threat Model (sample-threat-model.md), API Contract (sample-api-contract.yaml)*