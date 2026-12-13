# web-dev-skill (`pro-web-app-builder`)

[![Validate Skill](https://github.com/prinsladani7/web-dev-skill/actions/workflows/validate.yml/badge.svg)](https://github.com/prinsladani7/web-dev-skill/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Skill Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](.agents/skills/pro-web-app-builder/CHANGELOG.md)

A complete, reusable **Agent Skill** (`pro-web-app-builder`) for planning, designing, architecting, implementing, testing, securing, optimizing, deploying, and operating production websites and web applications.

Compatible with **Google Antigravity**, **Claude Code**, **OpenAI Codex**, and any tool implementing the [Agent Skills](https://agentskills.io) / `.agents/skills/` standard.

---

## What's Inside

- **Skill Manifest**: [`.agents/skills/pro-web-app-builder/SKILL.md`](.agents/skills/pro-web-app-builder/SKILL.md) — Operating contract, progressive disclosure routing, deliverables, and Definition of Done
- **14 Reference Modules** ([`references/`](.agents/skills/pro-web-app-builder/references/)) — Loaded on demand per SDLC phase:
  - Discovery & PRD, UX & Design System, Frontend Engineering, Backend & API, Data & Migrations
  - Security Baseline, Privacy & Legal, SEO & Performance, Accessibility (WCAG 2.2 AA), Testing & QA
  - 17 Product-Type Checklists, Deployment & Operations, RFC 7807 Error Handling, and 12 Templates
- **8 Realistic Example Artifacts** ([`examples/`](.agents/skills/pro-web-app-builder/examples/)) — Complete PRD, STRIDE threat model, ADR, OpenAPI 3.1 contract, data model & GDPR privacy map, component spec, release checklist, and incident runbook
- **4 Reusable Resource Templates** ([`resources/`](.agents/skills/pro-web-app-builder/resources/)) — Acceptance criteria JSON Schema (Draft 07), risk register CSV, release checklist template, and ADR template
- **4 Automation Scripts** ([`scripts/`](.agents/skills/pro-web-app-builder/scripts/)) — Pre-flight checks (`preflight.sh`), secret scanning (`check-secrets.sh`), markdown link verification (`verify-links.mjs`), and git release report generator (`release-report.py`)
- **Cross-Platform Installers & CI** — [`install.sh`](install.sh), [`install.ps1`](install.ps1), [`tests/validate_skill.py`](tests/validate_skill.py), and [GitHub Actions CI](.github/workflows/validate.yml)

---

## Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/prinsladani7/web-dev-skill.git
cd web-dev-skill
```

### 2. Install into your project or global agent config

**macOS / Linux / Git Bash:**

```bash
# Install into a project workspace (Antigravity / .agents/skills)
./install.sh --project /path/to/your-app

# Install into a project for Claude Code (.claude/skills)
./install.sh --project /path/to/your-app --target claude

# Install globally for both Antigravity and Claude Code
./install.sh --global --target all
```

**Windows (PowerShell):**

```powershell
# Install into a project workspace (.agents\skills)
.\install.ps1 -Project C:\path\to\your-app

# Install into a project for Claude Code (.claude\skills)
.\install.ps1 -Project C:\path\to\your-app -Target claude

# Install globally for both Antigravity and Claude Code
.\install.ps1 -Global -Target all
```

**Manual copy or Git submodule:**

```bash
# Copy skill folder directly
cp -r .agents/skills/pro-web-app-builder /path/to/your-app/.agents/skills/

# Or add as a git submodule
git submodule add https://github.com/prinsladani7/web-dev-skill.git .agents/skills/web-dev-skill
```

---

## Repository Structure

```text
web-dev-skill/
├── .agents/
│   └── skills/
│       └── pro-web-app-builder/
│           ├── SKILL.md                  # Skill manifest & operating contract
│           ├── README.md                 # Detailed skill guide
│           ├── CHANGELOG.md              # Version history
│           ├── SOURCE_REGISTER.md        # Source traceability matrix
│           ├── LICENSE                   # MIT License
│           ├── references/               # 14 progressive-disclosure modules
│           ├── examples/                 # 8 reference artifacts (PRD, OpenAPI, ADR, etc.)
│           ├── resources/                # 4 JSON/CSV/Markdown templates
│           └── scripts/                  # preflight.sh, check-secrets.sh, verify-links.mjs, release-report.py
├── .github/
│   ├── workflows/validate.yml            # Automated CI validation
│   ├── ISSUE_TEMPLATE/                   # Bug report & feature request templates
│   └── pull_request_template.md          # PR evidence template
├── tests/
│   └── validate_skill.py                 # Repository & artifact validation suite
├── install.sh                            # macOS / Linux / Git Bash installer
├── install.ps1                           # Windows PowerShell installer
├── package.json                          # Zero-dependency convenience scripts
├── AGENTS.md                             # Repository maintenance rules
├── CONTRIBUTING.md                       # Contribution workflow & standards
├── SECURITY.md                           # Security policy & reporting
└── LICENSE                               # MIT License
```

---

## 9-Phase Lifecycle & Progressive Disclosure

To keep context focused, load only the reference module(s) relevant to the current phase:

| Phase | Relevant References | Key Outputs |
|-------|---------------------|-------------|
| **1. Inspect** | `discovery-and-prd.md`, `templates.md` | Project Brief, codebase/config inventory |
| **2. Discover** | `discovery-and-prd.md`, `product-type-checklists.md`, `templates.md` | PRD, Personas, Sitemap, User Flows |
| **3. Specify** | `templates.md`, `accessibility.md` | Requirements, Acceptance Criteria (`AC-IDs`) |
| **4. Architect** | `backend-and-api.md`, `data-and-migrations.md`, `security-baseline.md`, `templates.md` | ADRs, Threat Model, OpenAPI Contract, Data Model |
| **5. Design** | `ux-and-design-system.md`, `accessibility.md`, `templates.md` | Design Tokens, Component Specs, 10 UI States |
| **6. Build** | `frontend-engineering.md`, `backend-and-api.md`, `error-handling.md` | Implementation, Unit & Integration Tests |
| **7. Harden & Verify** | `testing-and-qa.md`, `security-baseline.md`, `accessibility.md`, `seo-and-performance.md` | E2E, SAST/Secret Scan, WCAG 2.2 AA, CWV |
| **8. Release** | `deployment-and-operations.md`, `templates.md`, `scripts/release-report.py` | Release Checklist (Gates A–H), Rollback Plan |
| **9. Operate** | `deployment-and-operations.md`, `templates.md` | Runbooks, Golden Signals, Incident Response |

---

## Validation & Verification

Run the full validation suite locally before committing:

```bash
# Python full validation suite (structure, schemas, OpenAPI YAML, CSV, links, fences)
python tests/validate_skill.py

# Link verification (offline / internal links & anchors)
node .agents/skills/pro-web-app-builder/scripts/verify-links.mjs --root . --skip-external --ci

# Secret pattern scan
bash .agents/skills/pro-web-app-builder/scripts/check-secrets.sh --ci

# Pre-flight environment & manifest checks
bash .agents/skills/pro-web-app-builder/scripts/preflight.sh --ci

# Or via npm scripts
npm run validate
```

---

## Evidence-Based Completion

Every release or quality gate reports one of four explicit verdicts:

| Verdict | Meaning |
|---------|---------|
| `PASS` | Criterion verified with direct command output, test results, or artifact inspection |
| `FAIL` | Criterion failed verification; blocks release for critical gates |
| `NOT APPLICABLE` | Criterion does not apply to the product type (justified) |
| `NOT VERIFIED` | Criterion applies but has not yet been executed |

---

## Contributing & Security

- Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.
- Report security concerns privately via [SECURITY.md](SECURITY.md).
- Licensed under the [MIT License](LICENSE).
