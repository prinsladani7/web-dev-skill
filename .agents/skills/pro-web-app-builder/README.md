# pro-web-app-builder

> **Google Antigravity Agent Skill** — A complete, reusable skill for planning, designing, architecting, implementing, testing, securing, optimizing, deploying, and maintaining excellent websites and web applications.

[![Skill Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](CHANGELOG.md)
[![Antigravity Compatible](https://img.shields.io/badge/Antigravity-1.0-green.svg)]()
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

---

## Overview

This skill implements the **Google Antigravity Agent Skills** specification for professional web and application development. It provides a comprehensive framework covering the entire software development lifecycle through 9 phases, with progressive disclosure of relevant reference materials, automated quality gates, and evidence-based completion criteria.

### Key Features

- **9-Phase Development Workflow**: Inspect → Discover → Specify → Architect → Design → Build → Harden & Verify → Release → Operate
- **14 Reference Modules**: Covering discovery, UX/design, frontend, backend, data, security, privacy, SEO/performance, accessibility, testing, product-type checklists, deployment, error handling, and templates
- **4 Automation Scripts**: Pre-flight checks, secret scanning, link verification, release reporting
- **8 Example Artifacts**: Real-world PRD, threat model, release checklist, ADR, API contract, data model, component spec, incident runbook
- **4 Resource Templates**: Acceptance criteria schema, risk register, release checklist template, ADR template
- **17 Product-Type Checklists**: Specialized for SaaS, E-commerce, Fintech, Healthcare, AI/LLM, and more
- **15-Point Security Hardening**: OWASP ASVS 5.0 + NIST SSDF/CSF 2.0 aligned
- **WCAG 2.2 AA Accessibility Baseline**: All 50+ success criteria
- **Core Web Vitals Targets**: LCP ≤2.5s, INP ≤200ms, CLS ≤0.1

---

## Installation

### Prerequisites

- Node.js ≥ 20.0.0
- pnpm ≥ 9.0.0 (or npm ≥ 10.0.0)
- Git ≥ 2.40.0
- Python ≥ 3.11 (for release-report.py)

### Quick Start

```bash
# Clone or add as a git submodule
git clone https://github.com/prinsladani7/web-dev-skill.git
cp -r web-dev-skill/.agents/skills/pro-web-app-builder /path/to/your/project/.agents/skills/

# Or run the repository installer (from cloned web-dev-skill)
./install.sh --project /path/to/your/project

# Or add as a git submodule
git submodule add https://github.com/prinsladani7/web-dev-skill.git .agents/skills/web-dev-skill

# Run pre-flight checks
cd /path/to/your/project
.agents/skills/pro-web-app-builder/scripts/preflight.sh

# Verify skill manifest
cat .agents/skills/pro-web-app-builder/SKILL.md
```

### IDE Integration

For VS Code, add to `.vscode/settings.json`:

```json
{
  "claude-code.skills": [
    ".agents/skills/pro-web-app-builder"
  ]
}
```

---

## Directory Structure

```
pro-web-app-builder/
├── SKILL.md                      # Main skill manifest & entry point
├── README.md                     # This file
├── CHANGELOG.md                  # Version history
├── SOURCE_REGISTER.md            # Source attribution register
├── LICENSE                       # MIT License
├── references/                   # 14 reference modules (progressive disclosure)
│   ├── discovery-and-prd.md
│   ├── ux-and-design-system.md
│   ├── frontend-engineering.md
│   ├── backend-and-api.md
│   ├── data-and-migrations.md
│   ├── security-baseline.md
│   ├── privacy-and-legal.md
│   ├── seo-and-performance.md
│   ├── accessibility.md
│   ├── testing-and-qa.md
│   ├── product-type-checklists.md
│   ├── deployment-and-operations.md
│   ├── error-handling.md
│   └── templates.md
├── scripts/                      # 4 automation scripts
│   ├── preflight.sh              # Pre-flight environment checks
│   ├── check-secrets.sh          # Secret scanning (35+ patterns)
│   ├── verify-links.mjs          # Markdown link verification
│   └── release-report.py         # Release report generator
├── examples/                     # 8 example artifacts
│   ├── sample-prd.md
│   ├── sample-threat-model.md
│   ├── sample-release-checklist.md
│   ├── sample-adr.md
│   ├── sample-api-contract.yaml
│   ├── sample-data-model.md
│   ├── sample-component-spec.md
│   └── sample-runbook.md
└── resources/                    # 4 resource templates
    ├── acceptance-criteria.schema.json
    ├── risk-register.template.csv
    ├── release-checklist.template.md
    └── adr.template.md
```

---

## Usage

### Phase-Based Workflow

The skill guides you through 9 phases. At each phase, **only load the reference files relevant to that phase** (progressive disclosure):

| Phase | Relevant References | Key Outputs |
|-------|---------------------|-------------|
| **1. Inspect** | `discovery-and-prd.md`, `templates.md` (Project Brief) | Project Brief, existing codebase analysis |
| **2. Discover** | `discovery-and-prd.md`, `product-type-checklists.md`, `templates.md` (Persona, Sitemap) | PRD, Personas, Sitemap, User Flows |
| **3. Specify** | `templates.md` (PRD, Acceptance Criteria), `accessibility.md` | Requirements, Acceptance Criteria (AC-IDs) |
| **4. Architect** | `backend-and-api.md`, `data-and-migrations.md`, `security-baseline.md`, `templates.md` (ADR, Threat Model, API Contract) | ADRs, Threat Model, API Contracts, Data Model |
| **5. Design** | `ux-and-design-system.md`, `accessibility.md`, `templates.md` (Component Spec) | Design System, Component Specs, UI States |
| **6. Build** | `frontend-engineering.md`, `backend-and-api.md`, `error-handling.md` | Implementation, Unit/Integration Tests |
| **7. Harden & Verify** | `testing-and-qa.md`, `security-baseline.md`, `accessibility.md`, `seo-and-performance.md` | E2E Tests, Security Scan, A11y Audit, Perf Budget |
| **8. Release** | `deployment-and-operations.md`, `templates.md` (Release Checklist), `scripts/release-report.py` | Release Checklist, Deployment, Rollback Plan |
| **9. Operate** | `deployment-and-operations.md`, `templates.md` (Incident Runbook) | Runbooks, Monitoring, Incident Response |

### Progressive Disclosure Pattern

```markdown
# At the start of each phase, the agent should load ONLY relevant references:

## Phase 4: Architect
> **LOAD**: `backend-and-api.md`, `data-and-migrations.md`, `security-baseline.md`, `templates.md` (ADR, Threat Model, API Contract sections)
> **SKIP**: `ux-and-design-system.md`, `frontend-engineering.md`, `testing-and-qa.md` (not needed yet)
```

### Running Automation Scripts

```bash
# Pre-flight checks (run before every session)
.agents/skills/pro-web-app-builder/scripts/preflight.sh

# Secret scanning (run before commit)
.agents/skills/pro-web-app-builder/scripts/check-secrets.sh

# Link verification (run on documentation changes; add --skip-external for offline/CI)
node .agents/skills/pro-web-app-builder/scripts/verify-links.mjs --root .agents/skills/pro-web-app-builder --skip-external

# Release report generation
python .agents/skills/pro-web-app-builder/scripts/release-report.py \
  --version 1.0.0 \
  --format markdown \
  --output release-report.md
```

---

## Quality Gates

The skill enforces **8 Quality Gates** (A-H) that must all pass before release:

| Gate | Focus | Tools |
|------|-------|-------|
| **A** | Code Quality | TypeScript, ESLint, Prettier, Bundle Size, Dependency Audit |
| **B** | Unit & Integration Tests | Vitest/Jest, Coverage ≥80%/70%, Contract Tests, Migration Tests |
| **C** | End-to-End Tests | Playwright, Cross-browser, Mobile, Auth, Offline |
| **D** | Accessibility | axe-core, Manual Keyboard/Screen Reader, WCAG 2.2 AA |
| **E** | Performance | Core Web Vitals, Lighthouse CI ≥90, Bundle Analysis |
| **F** | Security | SAST/DAST, Dependency Scan, Secret Scan, Pen Test, RLS |
| **G** | Operational Readiness | Runbooks, Alerting, Dashboards, Tracing, Backup, Capacity |
| **H** | Compliance & Legal | DPIA, DPA, Privacy Policy, Accessibility Statement, Security.txt |

---

## Product-Type Checklists

The skill includes **17 specialized product-type checklists** plus a universal baseline:

1. **SaaS / B2B Platform** — Multi-tenancy, billing, teams, admin portal
2. **E-commerce / Retail** — Cart, checkout, payments, inventory, orders
3. **Content / Publishing** — CMS, SEO, editorial workflow, media
4. **Fintech / Banking** — Ledger, compliance, KYC/AML, PCI DSS
5. **Healthcare / Telemedicine** — HIPAA, PHI, appointments, prescriptions
6. **Real Estate / Property** — Listings, maps, tours, CRM, contracts
7. **Education / LMS** — Courses, progress, SCORM/xAPI, certifications
8. **Travel / Hospitality** — Booking, availability, pricing, reviews
9. **Marketplace / Two-Sided** — Supply/demand, matching, payouts, trust
10. **Developer Tools / API** — DX, docs, sandbox, rate limits, versioning
11. **Internal Tools / Admin** — RBAC, audit logs, low-code, approval flows
12. **Mobile / PWA** — Offline-first, push, app store, biometrics
13. **AI / LLM-Powered** — Prompts, RAG, eval, safety, cost, streaming
14. **Web3 / Blockchain** — Wallets, transactions, gas, signatures, custody
15. **Hardware / IoT Companion** — BLE/MQTT, firmware, telemetry, provisioning
16. **Government / Civic** — Accessibility, transparency, records, auth
17. **Nonprofit / Fundraising** — Donations, recurring, tax receipts, CRM

---

## Security Baseline (15-Point Checklist)

1. **Authentication** — MFA, session management, passwordless options
2. **Authorization** — RBAC/ABAC, RLS, zero-trust, privilege separation
3. **Input Validation** — Schema validation, sanitization, parser safety
4. **Output Encoding** — Context-aware encoding, CSP, XSS prevention
5. **Secrets Management** — Vault, rotation, no hardcoded secrets
6. **API Security** — Rate limiting, authZ, schema validation, versioning
7. **Data Protection** — Encryption at rest/transit, PII handling, key management
8. **Infrastructure** — IaC scanning, least privilege, network segmentation
9. **Supply Chain** — SBOM, dependency pinning, provenance, SLSA
10. **Logging & Monitoring** — Structured logs, PII redaction, alerting
11. **Incident Response** — Runbooks, SEV levels, forensics, comms
12. **Privacy by Design** — Data minimization, consent, DSR automation
13. **Client-Side Security** — CSP, SRI, trusted types, COOP/COEP
14. **File Upload Safety** — Type validation, scanning, CDN isolation
15. **Webhook Security** — Signature verification, replay protection, idempotency

---

## Accessibility (WCAG 2.2 AA)

All **50+ success criteria** organized by POUR principles:

- **Perceivable** (1.1–1.4): Text alternatives, adaptable, distinguishable
- **Operable** (2.1–2.5): Keyboard, enough time, seizures, navigable, input modalities
- **Understandable** (3.1–3.3): Readable, predictable, input assistance
- **Robust** (4.1): Compatible, status messages

**Component-level requirements** for: Buttons, Links, Forms, Modals, Tables, Navigation, Tooltips, Carousels, Accordions, Tabs, Feeds, Charts.

---

## Core Web Vitals Targets

| Metric | Target | Measurement |
|--------|--------|-------------|
| **LCP** (Largest Contentful Paint) | ≤ 2.5s | p75 RUM |
| **INP** (Interaction to Next Paint) | ≤ 200ms | p75 RUM |
| **CLS** (Cumulative Layout Shift) | ≤ 0.1 | p75 RUM |
| **TTFB** (Time to First Byte) | ≤ 800ms | p75 RUM |
| **FCP** (First Contentful Paint) | ≤ 1.8s | p75 RUM |

**Lighthouse CI Thresholds**: Performance ≥ 90, Accessibility ≥ 90, Best Practices ≥ 90, SEO ≥ 90

---

## Evidence-Based Completion

Every task requires **verifiable evidence**:

| Verdict | Meaning |
|---------|---------|
| **PASS** | Criterion met with evidence (test output, screenshot, log, metric) |
| **FAIL** | Criterion not met; evidence shows gap |
| **NOT APPLICABLE** | Criterion doesn't apply to this product/type; justified |
| **NOT VERIFIED** | Criterion applies but not yet checked; flagged for follow-up |

**No task is complete without evidence.**

---

## Examples Gallery

| Example | Description | Template Used |
|---------|-------------|---------------|
| `sample-prd.md` | Team Workspace Collaboration Platform PRD | PRD Template |
| `sample-threat-model.md` | STRIDE threat model for real-time collab | Threat Model Template |
| `sample-release-checklist.md` | v1.0.0 release with all 8 gates | Release Checklist Template |
| `sample-adr.md` | Yjs + Hocuspocus + Supabase architecture | ADR Template |
| `sample-api-contract.yaml` | OpenAPI 3.1 spec for Team Workspace API | API Contract Template |
| `sample-data-model.md` | ERD, privacy map, retention, DPIA | Data Model Template |
| `sample-component-spec.md` | CollaborativeEditor (ProseMirror + Yjs) | Component Spec Template |
| `sample-runbook.md` | Sync failure incident response | Incident Runbook Template |

---

## Customization

### Adding Product Types

1. Add new checklist to `references/product-type-checklists.md`
2. Create example PRD in `examples/`
3. Update `SKILL.md` product-type routing table

### Adding References

1. Create new `.md` in `references/`
2. Add to `SKILL.md` progressive disclosure routing table
3. Update `templates.md` if new templates needed

### Modifying Quality Gates

Edit `references/testing-and-qa.md` Gate definitions and CI pipeline configuration.

---

## Validation

Run the skill validation suite:

```bash
# 1. Structural validation
test -f SKILL.md && echo "✓ SKILL.md exists"
test -d references && echo "✓ references/ exists"
test -d scripts && echo "✓ scripts/ exists"
test -d examples && echo "✓ examples/ exists"
test -d resources && echo "✓ resources/ exists"

# 2. Reference count (should be 14)
ls references/*.md | wc -l

# 3. Script executability
test -x scripts/preflight.sh && echo "✓ preflight.sh executable"
test -x scripts/check-secrets.sh && echo "✓ check-secrets.sh executable"

# 4. Example count (should be 8: 7 .md + 1 .yaml)
ls -1 examples | wc -l

# 5. Resource count (should be 4)
ls -1 resources | wc -l

# 6. Run preflight
./scripts/preflight.sh

# 7. Run secret scan (should find no secrets in skill itself)
./scripts/check-secrets.sh

# 8. Verify links
node scripts/verify-links.mjs --root . --skip-external

# 9. Generate release report
python scripts/release-report.py --version 1.0.0 --format json
```

---

## Test Scenarios

The skill is validated against **8 test scenarios**:

| Scenario | Product Type | Key Challenges |
|----------|--------------|----------------|
| 1. Greenfield SaaS | SaaS/B2B | Multi-tenancy, billing, real-time collab |
| 2. E-commerce Migration | E-commerce | PCI DSS, inventory, checkout optimization |
| 3. Fintech Dashboard | Fintech | Ledger accuracy, compliance, audit trails |
| 4. Healthcare Portal | Healthcare | HIPAA, PHI, appointments, prescriptions |
| 5. AI Chat Application | AI/LLM | Streaming, RAG, eval, safety, cost control |
| 6. Internal Admin Tools | Internal Tools | RBAC, audit logs, low maintenance |
| 7. Mobile PWA | Mobile/PWA | Offline-first, push, app store |
| 8. Nonprofit Donation | Nonprofit | Recurring donations, tax receipts, CRM |

---

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make changes following the skill's own quality gates
4. Run validation suite
5. Submit PR with evidence of all gates passing

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

## Attribution

This skill is built on the **Google Antigravity Agent Skills** specification. Source materials:

- Antigravity Master Execution Prompt
- Antigravity Unified Web & App Architect Playbook
- Antigravity Professional Website and App Builder Skill Playbook

---

## Support

- **Issues**: [GitHub Issues](https://github.com/prinsladani7/web-dev-skill/issues)
- **Discussions**: [GitHub Discussions](https://github.com/prinsladani7/web-dev-skill/discussions)
- **Security**: Report vulnerabilities privately via [GitHub Security Advisories](https://github.com/prinsladani7/web-dev-skill/security/advisories)

---

*Generated with the Google Antigravity Agent Skills framework*