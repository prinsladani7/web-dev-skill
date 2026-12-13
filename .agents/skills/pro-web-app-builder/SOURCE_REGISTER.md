# Source Register

This document maps every component of the `pro-web-app-builder` skill to its source in the three Antigravity source documents. This ensures traceability and enables updates when source materials evolve.

---

## Source Documents

| ID | Document | Version/Date | Description |
|----|----------|--------------|-------------|
| **SRC-001** | Antigravity Master Execution Prompt | Primary | Master execution prompt defining skill architecture, directory structure, operating contract, progressive disclosure, quality gates, evidence-based completion |
| **SRC-002** | Antigravity Unified Web & App Architect Playbook | Secondary | Architect playbook with 17 product-type checklists, 15-point security hardening, 20 SaaS UX patterns, 20 loader families, 10 UI states, RFC 7807, Core Web Vitals, WCAG 2.2 AA |
| **SRC-003** | Antigravity Professional Website and App Builder Skill Playbook | Tertiary | Skill playbook with 9-phase workflow, reference module specifications, script specifications, example artifact specifications, resource schema specifications, validation requirements |

---

## Skill Manifest

| Skill Component | Source | Section/Page | Notes |
|-----------------|--------|--------------|-------|
| YAML Frontmatter (name, version, description, categories, phases, references, scripts, examples, resources, qualityGates, productTypes, progressiveDisclosure, operatingContract) | SRC-001 | "Skill Manifest (SKILL.md)" | Exact structure from master prompt |
| Operating Contract | SRC-001 | "Operating Contract" | 12 rules copied verbatim |
| Progressive Disclosure Routing Table | SRC-001 | "Progressive Disclosure (Mandatory)" | 9 phases × reference mapping |
| Skill vs Always-On Rules vs Project Context Table | SRC-001 | "Skill vs. Always-On Rules vs. Project Context" | 3-column classification |
| Agent Deliverables | SRC-001 | "Agent Deliverables (Per Phase)" | 9 phases × deliverable types |
| Definition of Done | SRC-001 | "Definition of Done (Global)" | 10 criteria |
| Quality Gates Reference | SRC-001 | "Quality Gates" | Gates A-H summarized |

---

## Reference Modules (14)

| Reference File | Primary Source | Secondary Source | Key Content Mapped |
|----------------|----------------|------------------|---------------------|
| `discovery-and-prd.md` | SRC-001 | SRC-003 | Pre-build discovery checklist, requirements/AC patterns, task sizing (XS-XXL), PRD template, Project Brief template, Persona template, Sitemap/User Flow template |
| `ux-and-design-system.md` | SRC-002 | SRC-003 | Core design principles (10), design system setup checklist, design token template, 20 SaaS interaction patterns, 20 loader/motion families, 10 UI state matrix, professional references |
| `frontend-engineering.md` | SRC-002 | SRC-003 | Architecture selection decision matrix (6 architectures), frontend engineering standards (15), component state requirements (6), accessibility requirements |
| `backend-and-api.md` | SRC-002 | SRC-003 | Backend organization (modular monolith), database practices, authZ design table (5 models), payments/integrations, API contract template |
| `data-and-migrations.md` | SRC-002 | SRC-003 | Data model/privacy map template, migration standards (expand-only), database constraints, sensitive data handling, tenant isolation (RLS), retention/deletion, backup/restore |
| `security-baseline.md` | SRC-002 | SRC-001 | 15-point security checklist, STRIDE threat modeling, OWASP ASVS 5.0/NIST SSDF/CSF 2.0 mapping, Supabase safeguards, file-upload safety, webhook verification, authorization test matrix |
| `privacy-and-legal.md` | SRC-002 | SRC-003 | 7 regulatory frameworks, data inventory mapping, consent management, DSR automation, privacy by design (7 principles), cookie compliance, vendor management (DPA), breach response, AI/ML privacy, legal pages checklist |
| `seo-and-performance.md` | SRC-002 | SRC-003 | Core Web Vitals targets (5 metrics), SEO technical foundation (3 pillars), rendering strategy selection (5 strategies), asset optimization, caching, resource hints, performance budgets, Lighthouse CI thresholds, migration checklist |
| `accessibility.md` | SRC-002 | SRC-003 | WCAG 2.2 AA all 50+ criteria (POUR), component-level requirements (12 components), testing requirements (automated + manual), accessibility annotations, common pitfalls (15), statement template |
| `testing-and-qa.md` | SRC-001 | SRC-002, SRC-003 | Testing pyramid (70/20/10), 7 test categories, test organization structure, test data management, 8 quality gates (A-H) with CI pipeline, flaky test protocol, release quality checklist |
| `product-type-checklists.md` | SRC-002 | SRC-003 | 17 product-type checklists + universal baseline (each with 5-10 specific items) |
| `deployment-and-operations.md` | SRC-002 | SRC-003 | Deployment strategy (3 envs, 4 patterns), IaC principles, release management (semver, conventional commits), observability (4 golden signals, 3 pillars), incident response (4 SEV levels), capacity planning, security operations, backup/DR, cost management, runbooks, change management, compliance operations |
| `error-handling.md` | SRC-002 | SRC-003 | RFC 7807 mandatory format, standard error types (8), HTTP status code usage, error handling principles (8), client-side patterns, logging/observability, error catalog template, testing error handling, frontend error boundaries, security considerations |
| `templates.md` | SRC-001 | SRC-003 | 12 templates: PRD, Project Brief, Persona, Sitemap/User Flow, Threat Model, Release Checklist, ADR, API Contract (OpenAPI), Data Model/Privacy Map, Component Spec, Incident Runbook, Feature Flag |

---

## Automation Scripts (4)

| Script | Source | Specification Section | Key Features |
|--------|--------|----------------------|--------------|
| `preflight.sh` | SRC-003 | "preflight.sh — Pre-flight Checks" | Node version ≥20, pnpm/npm, deps, TS/ESLint/Prettier configs, .env.example, secrets baseline, git hooks, required directories, SKILL.md manifest |
| `check-secrets.sh` | SRC-003 | "check-secrets.sh — Secret Scanning" | 35+ patterns (AWS, Stripe, GitHub, Slack, Google, JWT, DB URLs, SendGrid, Twilio, Algosia, generic), exit codes, allowlist support |
| `verify-links.mjs` | SRC-003 | "verify-links.mjs — Link Verification" | External HTTP (HEAD/GET), internal file existence, anchor validation, email format, reference-style links, concurrency control, CI-friendly exit codes |
| `release-report.py` | SRC-003 | "release-report.py — Release Report Generator" | Conventional commits parsing, markdown/JSON/changelog formats, date range filtering, breaking change detection, contributor stats |

---

## Example Artifacts (8)

| Example File | Source Template | Source Document | Domain Context |
|--------------|-----------------|-----------------|----------------|
| `sample-prd.md` | PRD Template (templates.md) | SRC-001, SRC-003 | Team Workspace Collaboration Platform (SaaS/B2B) |
| `sample-threat-model.md` | Threat Model Template (templates.md) | SRC-002, SRC-003 | Real-time collaboration (STRIDE, 25+ threats) |
| `sample-release-checklist.md` | Release Checklist Template (templates.md) | SRC-001, SRC-003 | v1.0.0 release with all 8 gates |
| `sample-adr.md` | ADR Template (templates.md) | SRC-001, SRC-003 | Yjs + Hocuspocus + Supabase Realtime architecture |
| `sample-api-contract.yaml` | API Contract Template (templates.md) | SRC-002, SRC-003 | Team Workspace API (OpenAPI 3.1) |
| `sample-data-model.md` | Data Model/Privacy Map Template (templates.md) | SRC-002, SRC-003 | Collaboration platform (ERD, GDPR Art. 30, DPIA) |
| `sample-component-spec.md` | Component Spec Template (templates.md) | SRC-002, SRC-003 | CollaborativeEditor (ProseMirror + Yjs) |
| `sample-runbook.md` | Incident Runbook Template (templates.md) | SRC-002, SRC-003 | Sync failure incident response |

---

## Resource Templates (4)

| Resource File | Source | Specification | Format |
|---------------|--------|---------------|--------|
| `acceptance-criteria.schema.json` | SRC-003 | "acceptance-criteria.schema.json — JSON Schema" | JSON Schema Draft 07 |
| `risk-register.template.csv` | SRC-003 | "risk-register.template.csv — CSV Template" | CSV with 15 pre-populated risks |
| `release-checklist.template.md` | SRC-003 | "release-checklist.template.md — Template" | Parameterized Markdown |
| `adr.template.md` | SRC-003 | "adr.template.md — Template" | Markdown with Mermaid diagrams |

---

## Documentation Files

| File | Source | Purpose |
|------|--------|---------|
| `README.md` | SRC-001, SRC-003 | Skill documentation, installation, usage, validation |
| `CHANGELOG.md` | SRC-001 | Version history following Keep a Changelog |
| `SOURCE_REGISTER.md` | SRC-001 | This file — source attribution register |
| `LICENSE` | Standard | MIT License |

---

## Key Concept Mappings

### 9-Phase Workflow
| Phase | SRC-001 | SRC-003 |
|-------|---------|---------|
| 1. Inspect | "Inspect" | Phase 1 specification |
| 2. Discover | "Discover" | Phase 2 specification |
| 3. Specify | "Specify" | Phase 3 specification |
| 4. Architect | "Architect" | Phase 4 specification |
| 5. Design | "Design" | Phase 5 specification |
| 6. Build | "Build" | Phase 6 specification |
| 7. Harden & Verify | "Harden & Verify" | Phase 7 specification |
| 8. Release | "Release" | Phase 8 specification |
| 9. Operate | "Operate" | Phase 9 specification |

### Quality Gates (A-H)
| Gate | SRC-001 | SRC-002 | SRC-003 |
|------|---------|---------|---------|
| A: Code Quality | "Gate A" | — | Testing spec |
| B: Unit & Integration | "Gate B" | — | Testing spec |
| C: E2E Tests | "Gate C" | — | Testing spec |
| D: Accessibility | "Gate D" | WCAG 2.2 AA | Testing spec |
| E: Performance | "Gate E" | Core Web Vitals | Testing spec |
| F: Security | "Gate F" | 15-point checklist | Testing spec |
| G: Operational Readiness | "Gate G" | Deployment/Operations | Testing spec |
| H: Compliance & Legal | "Gate H" | Privacy/Legal | Testing spec |

### Product Types (17)
All 17 product types defined in **SRC-002** "Product-Type Checklists" section, with universal baseline.

### Security Checklist (15 Points)
All 15 points from **SRC-002** "15-Point Security Hardening Checklist" mapped to OWASP ASVS 5.0 and NIST SSDF/CSF 2.0.

### UX Patterns (20)
All 20 SaaS UX patterns from **SRC-002** "20 SaaS UX Patterns with Acceptance Criteria" with acceptance criteria format.

### Loader Families (20)
All 20 loader/motion families from **SRC-002** "20 Loading Animation Families" with use cases and accessibility notes.

### UI States (10)
All 10 mandatory UI states from **SRC-002** "10 Mandatory UI States" with visual, behavior, ARIA requirements.

---

## Verification Checklist

Use this to verify all skill components trace back to source documents:

- [ ] All 14 reference modules have source mappings
- [ ] All 4 scripts have source specification mappings
- [ ] All 8 examples reference their template source
- [ ] All 4 resources reference their specification source
- [ ] All 3 documentation files have purpose defined
- [ ] 9-phase workflow maps to both SRC-001 and SRC-003
- [ ] 8 quality gates map to SRC-001, SRC-002, SRC-003
- [ ] 17 product types map to SRC-002
- [ ] 15 security points map to SRC-002 with standards references
- [ ] 20 UX patterns map to SRC-002
- [ ] 20 loader families map to SRC-002
- [ ] 10 UI states map to SRC-002
- [ ] RFC 7807 error format maps to SRC-002
- [ ] Core Web Vitals targets map to SRC-002
- [ ] WCAG 2.2 AA criteria map to SRC-002

---

## Update Procedure

When source documents are updated:

1. **Identify changed sections** in SRC-001, SRC-002, SRC-003
2. **Update this register** with new mappings
3. **Update affected skill components** (references, scripts, examples, resources)
4. **Increment skill version** per CHANGELOG.md policy
5. **Run validation suite** to ensure completeness

---

*This register ensures the `pro-web-app-builder` skill remains synchronized with the Google Antigravity Agent Skills specification.*