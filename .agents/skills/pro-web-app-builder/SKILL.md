---
name: pro-web-app-builder
description: Plans, designs, builds, tests, secures, and prepares websites and web applications for release. Use for new web products, major features, UI/UX redesigns, security hardening, QA, SEO, deployment, or production-readiness reviews.
---

# Professional Web & App Builder

## Operating Contract

1. **Inspect** the existing repository, runtime, routes, data model, tests, deployment setup, and current behavior before editing.
2. **Classify** product type, users, sensitive data, jurisdictions, risk, and critical journeys.
3. **Load only the relevant files** from `references/`.
4. **Write a scoped plan** with tasks, dependencies, acceptance criteria, risks, and release gates.
5. **Prefer simple, maintainable architecture** and native platform semantics. Do not introduce dependencies without need.
6. **Never put privileged secrets in client code**. Enforce authorization on the server for every protected action and object.
7. **Implement loading, empty, success, validation, error, offline, and recovery states** for each critical interaction.
8. **Run relevant tests and inspect results**. Never claim unrun checks passed.
9. **Block release** on unmitigated critical security issues, failed critical journeys, missing restore/rollback capability, or required legal review.
10. **Deliver a summary**, changed-file list, test evidence, known limitations, residual risks, and next steps.

## Load References (Progressive Disclosure)

Load only the reference module(s) relevant to the current task:

- **Discovery/Requirements**: `references/discovery-and-prd.md`
- **UX/Design System**: `references/ux-and-design-system.md`
- **Frontend Engineering**: `references/frontend-engineering.md`
- **Backend & API**: `references/backend-and-api.md`
- **Data & Migrations**: `references/data-and-migrations.md`
- **Security Baseline**: `references/security-baseline.md`
- **Privacy & Legal**: `references/privacy-and-legal.md`
- **SEO & Performance**: `references/seo-and-performance.md`
- **Accessibility**: `references/accessibility.md`
- **Testing & QA**: `references/testing-and-qa.md`
- **Product-Type Checklists**: `references/product-type-checklists.md`
- **Deployment & Operations**: `references/deployment-and-operations.md`
- **Error Handling**: `references/error-handling.md`
- **Templates**: `references/templates.md`

## Supporting Assets & Scripts

- **Examples (`examples/`)**: Reference PRD, STRIDE threat model, ADR, OpenAPI 3.1 contract, data model/privacy map, component spec, release checklist, and incident runbook.
- **Resources (`resources/`)**: Acceptance criteria JSON Schema (`acceptance-criteria.schema.json`), risk register CSV, release checklist template, and ADR template.
- **Automation (`scripts/`)**: `preflight.sh`, `check-secrets.sh`, `verify-links.mjs`, and `release-report.py`.

## Skill vs Always-On Rules vs Project Context

| Mechanism | Purpose | Example |
|-----------|---------|---------|
| **Skill** | Reusable multi-step workflow and detailed domain playbooks | Build a new SaaS feature securely |
| **Always-On Rules** | Short constraints that should apply to every turn in this repository | Never commit secrets; use TypeScript strict mode; run tests |
| **Project Context** | Facts unique to this application | SmartDine uses a specific payment provider, roles, database schema, and deployment target |

## Agent Deliverables Per Engagement

- Project classification and assumptions register
- PRD / user stories and prioritized backlog
- Sitemap, user flows, low-fidelity layout notes, and design tokens
- Architecture decision record, data model, API contract, and migration plan
- Threat model, privacy data map, and compliance discovery matrix
- Implementation plan and completed code
- Test plan, test results, known defects, and accessibility notes
- Deployment, rollback, backup/restore evidence, monitoring and handover

## Definition of Done

A task is complete only when:
- Code is implemented, reviewed, and merged
- Tests pass (unit, integration, E2E as applicable)
- Security checks pass (authorization tests, secret scan, dependency scan)
- Accessibility validated against WCAG 2.2 AA for critical journeys
- Performance budgets met (LCP ≤2.5s, INP ≤200ms, CLS ≤0.1 at 75th percentile)
- Documentation updated (README, CHANGELOG, API docs)
- Deployment verified with rollback tested
- Residual risks documented and accepted by owner