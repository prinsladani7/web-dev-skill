# Testing and Quality Assurance Standards

## Testing Pyramid Strategy

```
                    ┌─────────────┐
                    │   E2E /     │  ← Few, high-value, critical user journeys
                    │  Integration │
                   ┌┴─────────────┴┐
                  │  Integration  │  ← Service/API, database, external integrations
                 ┌┴────────────────┴┐
                │     Unit        │  ← Many, fast, isolated, deterministic
               ┌┴──────────────────┴┐
```

**Ratio Guideline**: 70% Unit / 20% Integration / 10% E2E (adjust for product type)

## Test Categories & Requirements

### Unit Tests
- **Scope**: Pure functions, utilities, hooks, components in isolation, business logic
- **Tools**: Vitest, Jest, node:test
- **Speed**: < 10ms per test; full suite < 30s
- **Coverage Targets**: 
  - Statements: ≥ 80%
  - Branches: ≥ 75%
  - Functions: ≥ 80%
  - Lines: ≥ 80%
- **Critical Paths**: 100% coverage (auth, payments, permissions, data mutations)

### Integration Tests
- **Scope**: API routes, database operations, external service adapters, authentication flows, background jobs
- **Tools**: Vitest/Jest with test containers, MSW for HTTP mocking, Supertest
- **Database**: Test against real database (test container or dedicated test DB); use transactions with rollback
- **External Services**: Mock with MSW or recorded fixtures; contract tests for critical providers

### End-to-End Tests
- **Scope**: Critical user journeys (signup, login, purchase, core workflow, admin actions)
- **Tools**: Playwright (preferred), Cypress
- **Browsers**: Chromium, Firefox, WebKit; mobile viewports
- **Environments**: Staging-like environment; seeded test data; isolated per test run
- **Count**: ≤ 20 core journeys; each < 60s; parallel execution

### Visual Regression Tests
- **Scope**: Design system components, key pages, responsive breakpoints
- **Tools**: Playwright visual comparison, Chromatic, Percy
- **Baseline**: Approved screenshots in repo; update via PR review

### Accessibility Tests
- **Automated**: axe-core in unit/integration/E2E; zero AA violations gate
- **Manual**: Per-release keyboard + screen reader testing (see accessibility.md)

### Performance Tests
- **Lab**: Lighthouse CI in PR; budgets enforced (see seo-and-performance.md)
- **Load**: k6 / Artillery for API endpoints; define RPS, latency percentiles, error rate thresholds
- **Regression**: Compare Core Web Vitals against baseline per deployment

### Security Tests
- **SAST**: Semgrep / CodeQL in CI; fail on high/critical
- **SCA**: Dependency audit (npm audit, Snyk, OWASP Dependency Check); fail on critical/unpatched
- **Secrets**: TruffleHog / git-secrets in pre-commit + CI
- **DAST**: OWASP ZAP baseline scan on staging (non-blocking, reported)

## Test Organization

```
tests/
├── unit/
│   ├── lib/              # Pure utilities, helpers
│   ├── hooks/            # Custom React/Vue/Svelte hooks
│   ├── components/       # Component logic (not rendering)
│   └── services/         # Business logic, domain services
├── integration/
│   ├── api/              # API route handlers
│   ├── db/               # Repository/data access layer
│   ├── auth/             # Authentication flows
│   ├── payments/         # Payment provider integration
│   └── external/         # Third-party service adapters
├── e2e/
│   ├── auth.spec.ts      # Login, signup, password reset, MFA
│   ├── core-flow.spec.ts # Primary user journey
│   ├── admin.spec.ts     # Admin-only actions
│   └── fixtures/         # Test data, page objects
├── visual/
│   ├── components/       # Design system component snapshots
│   └── pages/            # Key page snapshots
├── performance/
│   ├── lighthouse.ci.js  # Lighthouse CI config
│   └── k6/               # Load test scripts
├── security/
│   ├── semgrep.yml       # Custom rules
│   └── zap-baseline.yaml # ZAP config
└── utils/
    ├── test-db.ts        # Database setup/teardown
    ├── msw-handlers.ts   # MSW request handlers
    └── fixtures/         # Shared test data factories
```

## Test Data Management

- **Factories**: Use factories (not fixtures) for dynamic, varied test data
- **Isolation**: Each test gets fresh database state (transaction rollback or truncate)
- **Seeding**: Deterministic seed for E2E; reusable factory methods
- **PII**: Never use real user data; generate synthetic with realistic patterns
- **Cleanup**: Automatic cleanup via `afterEach` / `afterAll` / database transactions

## Quality Gates (Enforced in CI)

### Gate A — Lint & Type Check
```bash
npm run lint        # ESLint (zero warnings)
npm run typecheck   # TypeScript strict mode (zero errors)
npm run format:check # Prettier
```

### Gate B — Unit & Integration Tests
```bash
npm run test:unit -- --coverage
npm run test:integration
# Coverage thresholds enforced
```

### Gate C — Build Success
```bash
npm run build       # Production build succeeds
# Bundle size budgets checked
```

### Gate D — E2E Tests
```bash
npm run test:e2e    # Playwright on staging-like env
# All critical journeys pass
```

### Gate E — Accessibility
```bash
npm run test:a11y   # axe-core zero AA violations
```

### Gate F — Performance Budgets
```bash
npm run lighthouse:ci # Budgets met (see seo-and-performance.md)
```

### Gate G — Security Scan
```bash
npm run security:scan # SAST + SCA + secrets; no critical findings
```

### Gate H — Visual Regression
```bash
npm run test:visual   # No unexpected visual changes (review required for updates)
```

## CI/CD Pipeline Structure

```yaml
# .github/workflows/ci.yml
jobs:
  gate-a:
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, lint, typecheck, format]
  
  gate-b:
    needs: gate-a
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, test:unit, test:integration]
    # Upload coverage
  
  gate-c:
    needs: gate-a
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, build]
    # Upload build artifacts, check bundle size
  
  gate-d:
    needs: [gate-b, gate-c]
    runs-on: ubuntu-latest
    services: [postgres, redis]  # or use test containers
    steps: [checkout, setup-node, cache, install, deploy:staging, test:e2e]
  
  gate-e:
    needs: gate-d
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, test:a11y]
  
  gate-f:
    needs: gate-d
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, lighthouse:ci]
  
  gate-g:
    needs: gate-a
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, security:scan]
  
  gate-h:
    needs: gate-d
    runs-on: ubuntu-latest
    steps: [checkout, setup-node, cache, install, test:visual]

  deploy-production:
    needs: [gate-d, gate-e, gate-f, gate-g, gate-h]
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps: [deploy:production, smoke:test, notify]
```

## Test Naming Conventions

- **Unit**: `describe('functionName', () => { it('should behavior when condition', () => {...}) })`
- **Integration**: `describe('POST /api/resource', () => { it('returns 201 when valid input', () => {...}) })`
- **E2E**: `test('user can complete purchase flow', async ({ page }) => {...})`
- **Visual**: `test('Button matches baseline', async ({ page }) => {...})`

## Flaky Test Protocol

1. **Quarantine** — Move to `tests/quarantine/` with `@flaky` tag; document failure pattern
2. **Investigate** — Root cause within 5 business days (timing, state leak, external dependency)
3. **Fix or Remove** — Fix the test or the code; delete if no longer valuable
4. **Never ignore** — Flaky tests erode confidence; zero tolerance in main branch

## Test Coverage Reporting

- **Per PR**: Diff coverage (new/changed lines) ≥ 80%
- **Per Release**: Overall coverage dashboard with trend
- **Critical Files**: 100% coverage enforced via `/* istanbul ignore next */` ban list

## Release Quality Checklist

- [ ] All quality gates (A-H) passing on main branch
- [ ] E2E tests passing on release candidate in staging
- [ ] Performance budgets met (no regression > 10%)
- [ ] Accessibility audit complete (manual + automated)
- [ ] Security scan clean (no critical/high unaddressed)
- [ ] Visual regression reviewed and approved
- [ ] Database migrations tested up/down on staging copy
- [ ] Rollback plan documented and tested
- [ ] Feature flags configured for gradual rollout
- [ ] Monitoring alerts configured for new/error patterns
- [ ] Runbook updated for new operational procedures