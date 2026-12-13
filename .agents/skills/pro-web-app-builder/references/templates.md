# Template Library

This file contains all standardized templates used across the skill. Each template is a starting point — adapt to project context, but preserve required fields and structure.

---

## 1. PRD Template (Product Requirements Document)

```markdown
# PRD: [Product/Feature Name]

## Meta
- **Author**: [Name]
- **Status**: [Draft / Review / Approved / Archived]
- **Version**: [1.0.0]
- **Date**: [YYYY-MM-DD]
- **Stakeholders**: [Product, Engineering, Design, Security, Legal, Ops]
- **Related**: [Links to RFCs, designs, tickets, prior PRDs]

## 1. Problem & Opportunity
### 1.1 Problem Statement
[What user/business problem are we solving? Quantify impact if possible.]

### 1.2 Opportunity Size
[TAM/SAM/SOM, revenue impact, user impact, strategic value]

### 1.3 Success Metrics (KPIs)
| Metric | Current | Target | Measurement Method |
|--------|---------|--------|-------------------|
| [Primary] | [Baseline] | [Target] | [Analytics query / SQL] |
| [Secondary] | [Baseline] | [Target] | [Analytics query / SQL] |

## 2. Users & Personas
### 2.1 Primary Personas
| Persona | Description | Key Needs | Pain Points |
|---------|-------------|-----------|-------------|
| [Name] | [Role/context] | [What they need] | [Current friction] |

### 2.2 User Journeys
[Reference user flow diagrams; link to Figma/Miro]

## 3. Scope
### 3.1 In Scope
- [Feature/requirement 1]
- [Feature/requirement 2]

### 3.2 Out of Scope
- [Explicitly excluded]
- [Future phase]

## 4. Functional Requirements
### 4.1 User Stories
| ID | Story | Acceptance Criteria | Priority | Effort |
|----|-------|---------------------|----------|--------|
| US-001 | As a [role], I want to [action], so that [benefit] | [GIVEN/WHEN/THEN] | P0 | M |

### 4.2 Business Rules
| Rule ID | Description | Enforcement Point |
|---------|-------------|-------------------|
| BR-001 | [Rule description] | [API / UI / Database] |

### 4.3 Edge Cases & Error Scenarios
| Scenario | Expected Behavior |
|----------|-------------------|
| [Edge case] | [Behavior] |

## 5. Non-Functional Requirements
| Category | Requirement | Target | Verification |
|----------|-------------|--------|--------------|
| Performance | [e.g., API p99 < 200ms] | [Value] | [Load test] |
| Security | [e.g., OWASP ASVS L2] | [Level] | [Pen test / scan] |
| Accessibility | WCAG 2.2 AA | Compliant | [Audit] |
| Reliability | [e.g., 99.9% uptime] | [SLA] | [Monitoring] |
| Scalability | [e.g., 10k concurrent users] | [Target] | [Load test] |
| Privacy | [GDPR/CCPA compliance] | [Standard] | [DPIA] |

## 6. Technical Approach
### 6.1 Architecture Decision
[Reference ADR; key choices: rendering, state, data, auth, integrations]

### 6.2 Data Model Changes
[New tables, columns, relationships; migration strategy]

### 6.3 API Contract
[OpenAPI spec link; new endpoints; breaking changes]

### 6.4 Integrations
| Service | Purpose | Auth | Contract | SLA |
|---------|---------|------|----------|-----|
| [Stripe] | [Payments] | [API key] | [Webhook + REST] | [99.9%] |

### 6.5 Security Considerations
[Threat model link; key mitigations; data classification]

### 6.6 Privacy Considerations
[Data map link; consent requirements; retention]

## 7. UX & Design
### 7.1 Design Files
[Figma link; prototype link; design system components used]

### 7.2 Accessibility Notes
[Specific considerations; screen reader flows; keyboard patterns]

### 7.3 Content Requirements
[Copy deck link; localization keys; legal review needed]

## 8. Release Plan
### 8.1 Phases
| Phase | Scope | Target Date | Gate |
|-------|-------|-------------|------|
| Alpha | [Internal] | [Date] | [Criteria] |
| Beta | [Limited users] | [Date] | [Criteria] |
| GA | [All users] | [Date] | [All gates pass] |

### 8.2 Rollout Strategy
[Feature flags; % rollout; canary; rollback plan]

### 8.3 Launch Checklist
- [ ] All quality gates passing
- [ ] Documentation updated
- [ ] Support trained
- [ ] Monitoring alerts configured
- [ ] Runbooks updated
- [ ] Legal/compliance sign-off

## 9. Risks & Mitigations
| Risk | Likelihood | Impact | Mitigation | Owner |
|------|------------|--------|------------|-------|
| [Risk description] | [H/M/L] | [H/M/L] | [Action] | [Name] |

## 10. Open Questions
| Question | Owner | Due Date | Resolution |
|----------|-------|----------|------------|
| [Question] | [Name] | [Date] | [Answer/Decision] |

## 11. Appendix
- [Links to research, competitor analysis, technical spikes, etc.]
```

---

## 2. Project Brief Template

```markdown
# Project Brief: [Project Name]

## Executive Summary
[2-3 sentences: what, why, for whom, outcome]

## Problem Statement
[What problem does this solve? Why now?]

## Target Audience
[Primary/secondary users; personas; segments]

## Success Definition
[How we know it's done and working; measurable outcomes]

## Key Deliverables
| Deliverable | Description | Owner | Due |
|-------------|-------------|-------|-----|
| [Item] | [Description] | [Name] | [Date] |

## Timeline & Milestones
| Milestone | Target Date | Status |
|-----------|-------------|--------|
| Discovery Complete | [Date] | [Status] |
| Design Approved | [Date] | [Status] |
| Alpha Release | [Date] | [Status] |
| Beta Release | [Date] | [Status] |
| GA Launch | [Date] | [Status] |

## Team & Roles
| Role | Name | Responsibility |
|------|------|----------------|
| Product Lead | | |
| Engineering Lead | | |
| Designer | | |
| Security Reviewer | | |
| Legal/Privacy | | |

## Budget & Resources
[Engineering capacity, design, external vendors, infrastructure budget]

## Risks & Constraints
| Risk/Constraint | Impact | Mitigation |
|-----------------|--------|------------|
| [Item] | [Description] | [Action] |

## Approval
| Role | Name | Signature | Date |
|------|------|-----------|------|
| Product | | | |
| Engineering | | | |
| Security | | | |
| Legal | | | |
```

---

## 3. Persona Template

```markdown
# Persona: [Name]

## Demographics
- **Role/Title**: [e.g., Senior Product Manager]
- **Company/Context**: [e.g., B2B SaaS, 200-person company]
- **Experience Level**: [Novice / Intermediate / Expert]
- **Tech Comfort**: [Low / Medium / High]

## Goals & Motivations
- **Primary Goal**: [What they're trying to achieve]
- **Secondary Goals**: [Related objectives]
- **Success Looks Like**: [How they measure win]

## Pain Points & Frustrations
- **Top Pain**: [Biggest friction today]
- **Workarounds**: [What they do now instead]
- **Deal Breakers**: [What would make them abandon]

## Behaviors & Context
- **Typical Workflow**: [Step-by-step current process]
- **Devices**: [Desktop / Mobile / Tablet / Multiple]
- **Environment**: [Office / Remote / Field / Mobile]
- **Frequency**: [Daily / Weekly / Monthly / Ad-hoc]
- **Time Pressure**: [High / Medium / Low]

## Mental Model
- **Concepts They Know**: [Domain terminology, workflows]
- **Concepts They Don't**: [Jargon, abstractions to avoid]
- **Expectations**: [How they expect things to work]

## Accessibility Needs
- [Screen reader / Keyboard only / High contrast / Reduced motion / Cognitive / None]

## Quotes
> "[Real or representative quote capturing their perspective]"

## Design Implications
- [What this persona means for IA, interaction, content, visual design]
```

---

## 4. Sitemap / User Flow Template

```markdown
# Sitemap: [Product Name]

## Information Architecture
```
Home
├── Public
│   ├── Landing Page
│   ├── Pricing
│   ├── Features
│   ├── Docs/Help
│   ├── Blog/Resources
│   ├── Login
│   └── Sign Up
├── Authenticated
│   ├── Dashboard
│   │   ├── Overview
│   │   ├── Analytics
│   │   └── Activity Feed
│   ├── [Core Feature 1]
│   │   ├── List/View
│   │   ├── Create/Edit
│   │   └── Detail
│   ├── [Core Feature 2]
│   ├── Settings
│   │   ├── Profile
│   │   ├── Team/Organization
│   │   ├── Billing
│   │   ├── Integrations
│   │   └── Security
│   └── Admin (role-gated)
│       ├── Users
│       ├── Audit Log
│       └── Configuration
└── Marketing/Sales (subdomain)
    ├── Demo Request
    └── Enterprise
```

## Key User Flows

### Flow 1: [Name - e.g., First-time Signup to Value]
```
Entry: Landing Page
→ Click "Start Free Trial"
→ Signup Form (email, password, name)
→ Email Verification
→ Onboarding Wizard
  → Step 1: Role/Use Case Selection
  → Step 2: Sample Data / Template Selection
  → Step 3: Invite Team (optional)
  → Step 4: First Action Tutorial
→ Dashboard (First Value Moment)
→ Success State: [Specific metric achieved]
Exit Points: [Where users drop; mitigation]
```

### Flow 2: [Name - e.g., Core Task Completion]
```
Entry: [Trigger]
→ [Step 1]
→ [Step 2: Decision Point]
  ├─ Path A: [Condition] → [Steps]
  └─ Path B: [Condition] → [Steps]
→ [Confirmation/Review]
→ [Completion]
→ [Follow-up: Notification, Next Steps]
Error States: [Each step error handling]
Accessibility: [Keyboard/screen reader path]
```

## Navigation Patterns
- **Primary**: [Top nav / Sidebar / Tabs / Command palette]
- **Secondary**: [Breadcrumbs / Context menu / Footer]
- **Mobile**: [Drawer / Bottom tabs / Hamburger]

## URL Structure
| Route | Auth | Layout | SEO |
|-------|------|--------|-----|
| / | Public | Marketing | Index |
| /dashboard | Auth | App | Noindex |
| /settings/* | Auth | App | Noindex |
| /admin/* | Admin | App | Noindex |
```

---

## 5. Threat Model Template

```markdown
# Threat Model: [Feature/System Name]

## Overview
- **Feature**: [Name]
- **Owner**: [Team/Person]
- **Date**: [YYYY-MM-DD]
- **Version**: [1.0]
- **Reviewers**: [Security, Engineering, Privacy]

## System Context
### Assets (What We Protect)
| Asset | Classification | Impact if Compromised |
|-------|----------------|----------------------|
| User PII | Confidential | High — regulatory, trust |
| Payment tokens | Restricted | Critical — financial, PCI |
| Auth tokens | Restricted | Critical — account takeover |
| Business IP | Confidential | High — competitive |

### Actors
| Actor | Trust Level | Access |
|-------|-------------|--------|
| End User | Low | Own data, public APIs |
| Admin | High | All tenant data, config |
| Support | Medium | Scoped read, no write |
| Attacker | None | Public endpoints only |
| Third-party Service | Medium | Defined API scope |

### Trust Boundaries
```
[Browser] <--HTTPS--> [CDN/WAF] <--HTTPS--> [API Gateway] <--mTLS--> [Services]
                                                              |
                                                      [Database (RLS)]
                                                              |
                                                      [External APIs]
```

### Data Flows
| Flow | From | To | Data | Protection |
|------|------|----|------|------------|
| User Login | Browser | Auth Service | Credentials | TLS, bcrypt |
| Payment | Browser | Payment Provider | Tokenized card | TLS, no PAN |
| Data Export | Admin UI | Browser | Tenant data | TLS, audit log |

## STRIDE Analysis

| Threat | Target | Likelihood | Impact | Existing Controls | Mitigation Needed | Verification Test | Residual Risk |
|--------|--------|------------|--------|-------------------|-------------------|-------------------|---------------|
| Spoofing | Auth endpoint | Medium | High | MFA, rate limit | Passkey support | Auth bypass tests | Low |
| Tampering | API payloads | Medium | High | Signature validation | Request signing | Integrity tests | Low |
| Repudiation | Audit logs | Low | Medium | Immutable logs | Signed logs | Log integrity test | Low |
| Info Disclosure | Error messages | High | Medium | RFC 7807 errors | Error catalog review | Error response scan | Low |
| DoS | Public APIs | Medium | High | Rate limit, WAF | Adaptive limits | Load test | Medium |
| Elevation | RBAC bypass | Low | Critical | Server-side authz | Authz test suite | Negative authz tests | Low |

## Abuse Cases
| Abuse Case | Description | Mitigation |
|------------|-------------|------------|
| Credential Stuffing | Automated login attempts | Rate limit, CAPTCHA, MFA, breach detection |
| Card Testing | Small auth attempts | Velocity limits, 3DS, fraud scoring |
| Data Scraping | Enumerate IDs | UUIDs, authz checks, rate limits |

## Security Requirements (From Analysis)
| Req ID | Requirement | Priority | Verification |
|--------|-------------|----------|--------------|
| SEC-001 | All mutations require CSRF token / SameSite | P0 | Test |
| SEC-002 | Payment webhooks verified via signature | P0 | Test |
| SEC-003 | Admin actions require step-up MFA | P0 | Test |

## Review & Approval
| Role | Name | Date | Status |
|------|------|------|--------|
| Security Lead | | | |
| Engineering Lead | | | |
| Privacy Officer | | | |
```

---

## 6. Release Checklist Template

```markdown
# Release Checklist: [Version] - [Date]

## Pre-Release (CI Gates)
- [ ] Gate A: Lint & Type Check — PASS
- [ ] Gate B: Unit & Integration Tests — PASS (Coverage: [X]%)
- [ ] Gate C: Build Success — PASS (Bundle: [X]KB)
- [ ] Gate D: E2E Tests — PASS ([N]/[N] journeys)
- [ ] Gate E: Accessibility — PASS (0 AA violations)
- [ ] Gate F: Performance Budgets — PASS (LCP: [X]ms, INP: [X]ms, CLS: [X])
- [ ] Gate G: Security Scan — PASS (0 Critical, [N] High with mitigation)
- [ ] Gate H: Visual Regression — PASS ([N] reviewed)

## Database & Migrations
- [ ] Migrations tested up/down on staging copy
- [ ] Migration rollback plan documented
- [ ] Backward-compatible (expand/migrate/contract)
- [ ] PITR verified before deploy

## Infrastructure & Config
- [ ] Terraform plan reviewed and approved
- [ ] Secrets rotated per schedule
- [ ] Feature flags configured (default off for new features)
- [ ] Capacity scaled for expected load
- [ ] CDN/WAF rules updated

## Monitoring & Alerting
- [ ] New dashboards deployed
- [ ] Alerts configured for new error patterns
- [ ] Runbooks updated/created
- [ ] Synthetic monitors added for critical paths
- [ ] Log sampling/retention configured

## Documentation
- [ ] API docs updated (OpenAPI spec)
- [ ] User-facing docs updated
- [ ] Runbooks updated
- [ ] Architecture decision record (ADR) written
- [ ] Changelog entry drafted

## Security & Compliance
- [ ] Threat model reviewed for changes
- [ ] DPIA updated (if personal data changes)
- [ ] Vendor DPA reviewed (new integrations)
- [ ] Cookie/tracker scan updated
- [ ] Accessibility statement updated

## Rollout Plan
- [ ] Canary %: [X]% for [Y] minutes
- [ ] Metrics to watch: [List golden signals + business]
- [ ] Rollback trigger: [Specific thresholds]
- [ ] Rollback time target: < 5 minutes
- [ ] On-call notified: [Name/Schedule]
- [ ] Status page standby: [Yes/No]

## Post-Deploy (T+30min)
- [ ] Smoke tests passing
- [ ] Error rate < [X]%
- [ ] Latency p99 < [X]ms
- [ ] Business metrics normal
- [ ] No alert storms
- [ ] Status page updated

## Sign-Off
| Role | Name | Approved | Time |
|------|------|----------|------|
| Release Manager | | ☐ | |
| Engineering Lead | | ☐ | |
| On-Call | | ☐ | |
| Product Lead | | ☐ | |
```

---

## 7. Architecture Decision Record (ADR) Template

```markdown
# ADR-[NNN]: [Title]

## Status
[Proposed / Accepted / Superseded / Deprecated]

## Context
[What is the problem? What forces are at play? Technical, business, team, timeline constraints.]

## Decision
[What we decided. Clear, actionable statement.]

## Consequences

### Positive
- [Benefit 1]
- [Benefit 2]

### Negative
- [Drawback 1]
- [Drawback 2]

### Risks
- [Risk 1 - Mitigation]
- [Risk 2 - Mitigation]

## Alternatives Considered
| Alternative | Pros | Cons | Why Not Chosen |
|-------------|------|------|----------------|
| [Option A] | [Pros] | [Cons] | [Reason] |
| [Option B] | [Pros] | [Cons] | [Reason] |

## Implementation Notes
- [Key implementation details, migration path, timeline]

## Related
- [Links to other ADRs, tickets, docs]

## Metadata
- **Date**: [YYYY-MM-DD]
- **Authors**: [Names]
- **Reviewers**: [Names]
- **Supersedes**: [ADR-NNN if applicable]
```

---

## 8. API Contract Template (OpenAPI Fragment)

```yaml
# OpenAPI 3.1 fragment for [Resource]
paths:
  /api/v1/{resource}:
    get:
      summary: List resources
      operationId: listResources
      security:
        - BearerAuth: [read:resource]
      parameters:
        - $ref: '#/components/parameters/page'
        - $ref: '#/components/parameters/pageSize'
        - $ref: '#/components/parameters/sort'
        - $ref: '#/components/parameters/filter'
      responses:
        '200':
          description: Paginated list
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/ResourceListResponse'
        '401':
          $ref: '#/components/responses/Unauthorized'
        '403':
          $ref: '#/components/responses/Forbidden'
        '429':
          $ref: '#/components/responses/RateLimited'
    post:
      summary: Create resource
      operationId: createResource
      security:
        - BearerAuth: [write:resource]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/ResourceCreateRequest'
      responses:
        '201':
          description: Created
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/ResourceResponse'
        '400':
          $ref: '#/components/responses/BadRequest'
        '401':
          $ref: '#/components/responses/Unauthorized'
        '403':
          $ref: '#/components/responses/Forbidden'
        '422':
          $ref: '#/components/responses/ValidationFailed'
        '429':
          $ref: '#/components/responses/RateLimited'

components:
  schemas:
    ResourceCreateRequest:
      type: object
      required: [name, type]
      properties:
        name:
          type: string
          minLength: 1
          maxLength: 100
        type:
          type: string
          enum: [A, B, C]
        metadata:
          type: object
          additionalProperties: true
      additionalProperties: false
    
    ResourceResponse:
      allOf:
        - $ref: '#/components/schemas/ResourceCreateRequest'
        - type: object
          required: [id, createdAt, updatedAt]
          properties:
            id:
              type: string
              format: uuid
            createdAt:
              type: string
              format: date-time
            updatedAt:
              type: string
              format: date-time
    
    ResourceListResponse:
      type: object
      required: [data, pagination]
      properties:
        data:
          type: array
          items:
            $ref: '#/components/schemas/ResourceResponse'
        pagination:
          $ref: '#/components/schemas/Pagination'
    
    Pagination:
      type: object
      required: [page, pageSize, total, totalPages]
      properties:
        page:
          type: integer
          minimum: 1
        pageSize:
          type: integer
          minimum: 1
          maximum: 100
        total:
          type: integer
        totalPages:
          type: integer

  parameters:
    page:
      name: page
      in: query
      schema:
        type: integer
        minimum: 1
        default: 1
    pageSize:
      name: pageSize
      in: query
      schema:
        type: integer
        minimum: 1
        maximum: 100
        default: 20
    sort:
      name: sort
      in: query
      schema:
        type: string
        pattern: '^[-+]?[a-zA-Z][a-zA-Z0-9_]*$'
    filter:
      name: filter
      in: query
      schema:
        type: string
        description: "Field:value,field:value; supports eq,ne,gt,gte,lt,lte,in,contains"

  responses:
    BadRequest:
      description: Malformed request
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ProblemDetails'
    Unauthorized:
      description: Authentication required
      headers:
        WWW-Authenticate:
          schema:
            type: string
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ProblemDetails'
    Forbidden:
      description: Insufficient permissions
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ProblemDetails'
    ValidationFailed:
      description: Validation error
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ValidationProblemDetails'
    RateLimited:
      description: Rate limit exceeded
      headers:
        Retry-After:
          schema:
            type: integer
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/ProblemDetails'

  schemas:
    ProblemDetails:
      type: object
      required: [type, title, status, detail, instance, requestId, timestamp]
      properties:
        type:
          type: string
          format: uri
        title:
          type: string
        status:
          type: integer
        detail:
          type: string
        instance:
          type: string
        requestId:
          type: string
        timestamp:
          type: string
          format: date-time
    
    ValidationProblemDetails:
      allOf:
        - $ref: '#/components/schemas/ProblemDetails'
        - type: object
          properties:
            errors:
              type: array
              items:
                type: object
                required: [field, code, message]
                properties:
                  field:
                    type: string
                  code:
                    type: string
                  message:
                    type: string
```

---

## 9. Data Model / Privacy Map Template

```markdown
# Data Model: [Feature/System]

## Entities
| Entity | Description | Primary Key | Indexes | RLS Policy |
|--------|-------------|-------------|---------|------------|
| users | User accounts | id (uuid) | email (unique), tenant_id | tenant隔离, owner访问 |
| organizations | Tenants | id (uuid) | slug (unique) | member访问 |
| memberships | User-Org links | (user_id, org_id) | user_id, org_id | owner/admin管理 |

## Columns & Classification
| Table | Column | Type | Classification | Purpose | Retention | Encryption |
|-------|--------|------|----------------|---------|-----------|------------|
| users | email | varchar(255) | Personal | Login/contact | Account life + 30d | At-rest |
| users | password_hash | varchar(255) | Credential | Auth | Active sessions only | bcrypt |
| users | full_name | varchar(100) | Personal | Display | Account life + 30d | At-rest |
| organizations | billing_email | varchar(255) | Financial | Invoices | 7 years (tax) | At-rest |

## Relationships
```mermaid
erDiagram
    ORGANIZATIONS ||--o{ MEMBERSHIPS : has
    USERS ||--o{ MEMBERSHIPS : belongs
    ORGANIZATIONS ||--o{ PROJECTS : owns
    PROJECTS ||--o{ TASKS : contains
```

## Privacy Map
| Data Category | Fields | Lawful Basis | Consent Required | Processor | Cross-Border | DPIA |
|---------------|--------|--------------|------------------|-----------|--------------|------|
| Account Identity | email, name, avatar | Contract | No | Auth0, DB | EU→US (SCC) | No |
| Usage Analytics | event, timestamp, metadata | Legitimate Interest | Opt-out | PostHog | EU→US (SCC) | If profiling |
| Payment | token, billing address | Contract/Legal | No | Stripe | EU→US (SCC) | No |

## Retention & Deletion
| Entity | Retention Trigger | Retention Period | Deletion Method | Legal Hold |
|--------|-------------------|------------------|-----------------|------------|
| users | Account deletion request | 30 days grace + immediate | Cascade (soft delete → hard) | Litigation |
| audit_logs | Creation | 7 years | Partition drop | Regulatory |
| analytics_events | Creation | 13 months | Partition drop | No |

## Migration Notes
- [Expand phase: new columns/tables]
- [Migrate phase: backfill strategy]
- [Contract phase: cleanup old columns]
```

---

## 10. Component Specification Template

```markdown
# Component Spec: [Component Name]

## Overview
- **Name**: [PascalCase]
- **Category**: [Form / Layout / Navigation / Feedback / Data Display / Overlay]
- **Status**: [Design / Development / Review / Released / Deprecated]
- **Owner**: [Team/Person]

## Purpose
[What problem does this component solve? When should it be used? When NOT?]

## API / Props
| Prop | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| variant | 'primary' \| 'secondary' \| 'ghost' | No | 'primary' | Visual style |
| size | 'sm' \| 'md' \| 'lg' | No | 'md' | Touch target size |
| disabled | boolean | No | false | Disables interaction |
| loading | boolean | No | false | Shows spinner, disables |
| onClick | (event) => void | No | - | Click handler |

## States (All Required)
| State | Visual | Behavior | ARIA |
|-------|--------|----------|------|
| Default | [Description/Image] | Interactive | - |
| Hover | [Description] | Cursor pointer | - |
| Focus-visible | [2px outline, 3:1] | Keyboard focus | - |
| Active | [Pressed] | Mouse down | - |
| Disabled | [Muted, no interaction] | Non-interactive | aria-disabled="true" |
| Loading | [Spinner, text "Loading"] | Non-interactive | aria-busy="true" |
| Selected | [Highlighted] | Toggle state | aria-pressed="true" |

## Variants
| Variant | Use Case | Visual Distinction |
|---------|----------|-------------------|
| Primary | Main CTA | Brand color, filled |
| Secondary | Alternative action | Outline, brand border |
| Ghost | Subtle action | No bg, text color |
| Danger | Destructive | Red, warning icon |

## Accessibility
- **Keyboard**: [Enter/Space activates; Arrow keys if grouped; Escape closes if overlay]
- **Screen Reader**: [Role, name, state announced; live region for loading]
- **Focus**: [Managed internally / Consumer manages]
- **Reduced Motion**: [Spinner respects prefers-reduced-motion]
- **Touch Target**: [≥ 44×44dp for primary; ≥ 24×24dp for dense]

## Usage Examples
```tsx
// Basic
<Button onClick={handleSubmit}>Submit</Button>

// Loading
<Button loading onClick={handleSave}>Save</Button>

// Danger
<Button variant="danger" onClick={handleDelete}>Delete</Button>
```

## Anti-Patterns (Do Not Do)
- ❌ Using for navigation (use Link)
- ❌ Nested interactive elements
- ❌ icon-only without aria-label
- ❌ Disabled via opacity only (use disabled prop)

## Testing Checklist
- [ ] Unit: renders all variants/states
- [ ] Unit: keyboard activation (Enter/Space)
- [ ] Unit: focus management
- [ ] Unit: disabled/loading prevent onClick
- [ ] Integration: form submission
- [ ] Visual: matches baseline (all states)
- [ ] A11y: axe-core pass
- [ ] A11y: screen reader (NVDA/VoiceOver)

## Related Components
- [Link to related components]
```

---

## 11. Incident Runbook Template

```markdown
# Runbook: [Service Name] - [Scenario]

## Metadata
- **Service**: [Name]
- **Scenario**: [e.g., Database Connection Exhaustion]
- **Severity**: [SEV-1/2/3]
- **Owner**: [Team]
- **Last Updated**: [YYYY-MM-DD]
- **Version**: [1.0]

## Symptoms
- [Alert name(s) that fire]
- [User-visible impact]
- [Log/error patterns]

## Diagnosis Steps
1. [Check dashboard X for metric Y]
2. [Run query Z to confirm]
3. [Check dependency W status]

## Mitigation (Immediate Relief)
### Option 1: [Name - e.g., Scale Read Replicas]
- **Command**: `[kubectl scale ...]`
- **Time**: ~2 min
- **Risk**: Low
- **Rollback**: `[kubectl scale ... --replicas=original]`

### Option 2: [Name - e.g., Enable Circuit Breaker]
- **Command**: `[feature-flag set circuit-breaker=true]`
- **Time**: ~30 sec
- **Risk**: Degraded functionality (read-only)
- **Rollback**: `[feature-flag set circuit-breaker=false]`

## Resolution (Root Cause Fix)
- [Permanent fix steps]
- [Ticket reference]
- [Deploy process]

## Verification
- [Metrics to confirm resolution]
- [Time to wait before closing]

## Escalation
| Condition | Escalate To | Timeframe |
|-----------|-------------|-----------|
| Mitigation fails | [Senior Engineer] | 10 min |
| Data loss risk | [Engineering Director] | 5 min |
| Security breach | [Security Lead] | Immediate |

## Communication
- **Status Page**: [Template message]
- **Slack Channel**: [#incident-xxx]
- **Stakeholders**: [Product, Support, Execs for SEV-1]

## Post-Incident
- [ ] Postmortem scheduled within 5 business days
- [ ] Action items created in tracker
- [ ] Runbook updated with lessons learned
```

---

## 12. Feature Flag Template

```markdown
# Feature Flag: [flag-name]

## Metadata
- **Key**: `feature-flag-key` (kebab-case, prefix: `ff_`)
- **Name**: [Human readable]
- **Description**: [What it controls]
- **Owner**: [Team/Person]
- **Created**: [YYYY-MM-DD]
- **Target Removal**: [YYYY-MM-DD] (max 90 days for temporary)

## Configuration
| Environment | Default | Rollout % | Targeting Rules |
|-------------|---------|-----------|-----------------|
| Local | true | 100% | - |
| Preview | true | 100% | - |
| Staging | true | 100% | - |
| Production | false | 0% | [Rules] |

## Targeting Rules (Production)
- [ ] Internal team (email domain)
- [ ] Beta users (user property `beta=true`)
- [ ] Gradual rollout: 5% → 25% → 50% → 100%
- [ ] Kill switch: `ff_kill_switch` overrides all

## Implementation
```typescript
// Client-side
const isEnabled = useFeatureFlag('ff_new-checkout');

// Server-side
if (await flags.isEnabled('ff_new-checkout', { userId, tenantId })) {
  // New code path
}
```

## Testing
- [ ] Unit: flag on → new path
- [ ] Unit: flag off → old path
- [ ] Integration: flag transition mid-session
- [ ] E2E: full journey with flag on/off

## Rollback Plan
- Set production default to `false` → immediate
- Verify old path works → 5 min
- Remove flag code → next sprint

## Metrics to Watch
- [Error rate comparison]
- [Latency comparison]
- [Business metric comparison]
- [User feedback]
```

---

## Template Usage Guidelines

1. **Copy, Don't Reference** — Duplicate the template into your project; modify freely
2. **Preserve Required Fields** — Marked fields are mandatory for quality gates
3. **Version Control** — Store templates in repo; evolve via PR
4. **Review Cadence** — Quarterly template review with tech leads
5. **Contribute Back** — Improvements to shared templates via skill PR