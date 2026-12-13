# Changelog

All notable changes to the `pro-web-app-builder` skill will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-12-13

### Added - Initial Release

#### Skill Manifest
- **SKILL.md**: Complete skill manifest with YAML frontmatter, operating contract, progressive disclosure routing, skill vs always-on rules vs project context table, agent deliverables, definition of done

#### Reference Modules (14)
- **discovery-and-prd.md**: Pre-build discovery checklist, requirements/acceptance criteria patterns, task sizing rules, PRD template, project brief template, persona template, sitemap/user flow template
- **ux-and-design-system.md**: Core design principles, design system setup checklist, design token template, 20 SaaS interaction patterns table, 20 loader/motion families, UI state matrix, professional product references
- **frontend-engineering.md**: Architecture selection decision matrix, frontend engineering standards, component state requirements, accessibility requirements
- **backend-and-api.md**: Backend organization, database practices, authentication/authorization design table, payments/integrations, API contract template
- **data-and-migrations.md**: Data model/privacy map template, migration standards, database constraints, sensitive data handling, tenant isolation, retention/deletion, backup/restore
- **security-baseline.md**: 15-point security checklist, threat modeling (STRIDE), OWASP ASVS 5.0/NIST SSDF/CSF 2.0, Supabase-specific safeguards, file-upload safety, webhook verification, authorization tests
- **privacy-and-legal.md**: Regulatory frameworks (GDPR, CCPA, LGPD, HIPAA, PCI DSS, COPPA, state laws), data inventory mapping, consent management, data subject rights, privacy by design, cookie compliance, vendor management, breach response, AI/ML privacy, legal pages checklist
- **seo-and-performance.md**: Core Web Vitals targets, SEO technical foundation (crawlability, on-page, technical), rendering strategy selection, asset optimization, caching, resource hints, performance budgets, Lighthouse CI thresholds, migration checklist
- **accessibility.md**: WCAG 2.2 AA conformance, all 50+ success criteria organized by POUR principles, component-level requirements, testing requirements (automated + manual), accessibility annotations, common pitfalls, accessibility statement template
- **testing-and-qa.md**: Testing pyramid (70/20/10), test categories (unit, integration, E2E, visual, accessibility, performance, security), test organization structure, test data management, 8 quality gates (A-H) with CI pipeline, flaky test protocol, release quality checklist
- **product-type-checklists.md**: 17 specialized product-type checklists (SaaS, E-commerce, Content, Fintech, Healthcare, Real Estate, Education, Travel, Marketplace, Dev Tools, Internal Tools, Mobile/PWA, AI/LLM, Web3, Hardware/IoT, Government, Nonprofit) plus universal baseline
- **deployment-and-operations.md**: Deployment strategy (environments, patterns, pre-deployment checklist), IaC principles (Terraform/OpenTofu, Kubernetes, policy as code), release management (versioning, process, rollback), observability (golden signals, three pillars, alerting, dashboards), incident response (severity levels, lifecycle, postmortem), capacity planning, security operations, backup/DR, cost management, runbooks, change management, compliance operations
- **error-handling.md**: RFC 7807 Problem Details mandatory format, standard error types, HTTP status code usage, error handling principles, client-side error handling patterns, logging/observability, error catalog, testing error handling, frontend error boundaries, security considerations
- **templates.md**: 12 reusable templates: PRD, Project Brief, Persona, Sitemap/User Flow, Threat Model, Release Checklist, ADR, API Contract (OpenAPI), Data Model/Privacy Map, Component Specification, Incident Runbook, Feature Flag

#### Automation Scripts (4)
- **scripts/preflight.sh**: Pre-flight checks (Node version, package manager, deps, TS/ESLint/Prettier configs, secrets, git hooks, directories, SKILL.md manifest)
- **scripts/check-secrets.sh**: Secret scanning with 35+ patterns (AWS, Stripe, GitHub, Slack, Google, JWT, DB URLs, etc.)
- **scripts/verify-links.mjs**: Link verification for markdown files (external HTTP, internal files, anchors, emails, reference-style)
- **scripts/release-report.py**: Release report generator from git history (conventional commits, markdown/JSON/changelog formats)

#### Example Artifacts (8)
- **examples/sample-prd.md**: Complete PRD for "Team Workspace Collaboration Platform" with all sections filled out
- **examples/sample-threat-model.md**: Comprehensive STRIDE threat model with assets, actors, trust boundaries, data flows, 25+ threats, abuse cases, security requirements, Supabase safeguards, file upload checklist, webhook verification, authorization test matrix
- **examples/sample-release-checklist.md**: Complete release checklist with 8 quality gates (A-H), release process steps, rollback plan, sign-off table, release artifacts
- **examples/sample-adr.md**: Architecture Decision Record for real-time collaboration (Yjs + Hocuspocus + Supabase Realtime), with alternatives considered, consequences, implementation plan, monitoring
- **examples/sample-api-contract.yaml**: Complete OpenAPI 3.1 specification for Team Workspace API with all endpoints, schemas, security, error responses
- **examples/sample-data-model.md**: Complete data model with ERD, table definitions, privacy data map (GDPR Art. 30), DPIA summary, retention schedule, tenant isolation
- **examples/sample-component-spec.md**: Complete component specification for CollaborativeEditor (ProseMirror + Yjs) with props, state machine, events, API integration, testing requirements, security, performance
- **examples/sample-runbook.md**: Incident runbook for real-time collaboration sync failure with triage decision tree, diagnostic procedures, remediation procedures, escalation path, post-incident actions

#### Resource Templates (4)
- **resources/acceptance-criteria.schema.json**: JSON Schema for structured acceptance criteria (Gherkin-style Given/When/Then with testability requirements)
- **resources/risk-register.template.csv**: CSV template for risk register with 15 pre-populated risks for real-time collaboration
- **resources/release-checklist.template.md**: Parameterized release checklist template with all 8 gates, release process, rollback plan, sign-off
- **resources/adr.template.md**: ADR template with status, context, decision, alternatives, consequences, implementation plan, monitoring, references

#### Documentation
- **README.md**: Complete skill documentation with installation, usage, directory structure, quality gates, product-type checklists, security baseline, accessibility, Core Web Vitals, examples gallery, customization, validation, test scenarios
- **SOURCE_REGISTER.md**: Source attribution register linking all skill content to Antigravity source documents

---

## [Unreleased]

### Planned
- Additional product-type checklists (Gaming, Streaming, Social Media)
- More example artifacts for different product types
- VS Code extension for skill integration
- GitHub Action for automated quality gate validation
- Multi-language support for templates (TypeScript, Python, Go)
- Skill composition patterns (composing with other Antigravity skills)

---

## Versioning Policy

- **Major**: Breaking changes to skill structure, removal of references/templates, changes to operating contract
- **Minor**: New reference modules, new product-type checklists, new example artifacts, new automation scripts
- **Patch**: Bug fixes in scripts, typo corrections in documentation, minor template improvements

---

## Upgrade Guide

### From 0.x to 1.0.0
This is the initial stable release. No upgrade needed.

---

## Contributors

- Google Antigravity Agent Skills Framework (source specification)
- Skill implementation based on three Antigravity source documents:
  - Antigravity Master Execution Prompt
  - Antigravity Unified Web & App Architect Playbook
  - Antigravity Professional Website and App Builder Skill Playbook

---

*Generated with the Google Antigravity Agent Skills framework*