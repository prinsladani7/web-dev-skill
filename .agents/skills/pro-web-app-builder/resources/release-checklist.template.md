# Release Checklist Template: [Product Name] v[Version]

> **Instructions**: Copy this template for each release. Check off every item. All items in "Pre-Release Gates" MUST pass before deployment. Use `[x]` for complete, `[ ]` for pending, `[-]` for not applicable. Add notes for any deviations.

---

## Release Metadata
- **Version**: [Major.Minor.Patch - e.g., 1.2.0]
- **Release Date**: [YYYY-MM-DD]
- **Release Manager**: [Name]
- **Branch**: `[release/vX.Y.Z]`
- **Tag**: `[vX.Y.Z]`
- **Previous Version**: [Previous version or N/A]
- **Deployment Target**: [Production / Staging / Canary]
- **Rollback Version**: [Previous stable version for rollback]

---

## Pre-Release Gates (All Must Pass)

### Gate A: Code Quality
- [ ] TypeScript strict mode: 0 errors (`npm run typecheck`)
- [ ] ESLint: 0 errors, 0 warnings (`npm run lint`)
- [ ] Prettier: All files formatted (`npm run format:check`)
- [ ] No `any` types in production code (allowlisted: [list exceptions])
- [ ] No `console.log`/`debugger` in production builds
- [ ] Bundle size budget: < [XXX]KB gzipped (current: [XXX]KB)
- [ ] Dependency audit: 0 critical, 0 high (`npm audit` / Snyk)
- [ ] License compliance: All deps OSI-approved (FOSSA scan)

### Gate B: Unit & Integration Tests
- [ ] Unit test coverage: ≥ 80% statements, ≥ 70% branches (current: [XX]% / [XX]%)
- [ ] Integration tests: All passing ([NNN] tests)
- [ ] Contract tests: API schemas validated against OpenAPI spec
- [ ] Database migration tests: Up + down verified on clean DB
- [ ] Auth flow tests: Login, OAuth, MFA, session refresh, logout
- [ ] RLS policy tests: [NNN]+ scenarios, all passing
- [ ] [Product-specific tests]: [Description]

### Gate C: End-to-End Tests
- [ ] Critical user journeys: [NN]/[NN] passing (Playwright/Cypress)
- [ ] Cross-browser: Chrome, Firefox, Safari (latest 2 versions)
- [ ] Mobile viewport: 375px, 768px, 1024px breakpoints
- [ ] Auth flows: Sign up, login, password reset, OAuth, MFA
- [ ] [Product-specific E2E]: [Description]
- [ ] Offline/Reconnect: Queue → sync verified (if applicable)

### Gate D: Accessibility (WCAG 2.2 AA)
- [ ] Automated: axe-core 0 violations (CI)
- [ ] Manual: Keyboard navigation all flows
- [ ] Manual: Screen reader (NVDA + VoiceOver) key journeys
- [ ] Manual: Zoom 200% no horizontal scroll
- [ ] Manual: Reduced motion respected
- [ ] Color contrast: All text 4.5:1, UI 3:1
- [ ] Focus indicators: Visible on all interactive elements
- [ ] ARIA: Live regions for real-time updates

### Gate E: Performance (Core Web Vitals)
- [ ] LCP: < 2.5s (p75 RUM: [X.X]s)
- [ ] INP: < 200ms (p75 RUM: [XXX]ms)
- [ ] CLS: < 0.1 (p75 RUM: [X.XX])
- [ ] Lighthouse CI: Performance ≥ 90, Best Practices ≥ 90
- [ ] Bundle analysis: No duplicate deps, tree-shaking verified
- [ ] Resource hints: preconnect, preload, prefetch configured
- [ ] Caching: Static assets 1yr immutable, HTML no-cache

### Gate F: Security
- [ ] SAST: 0 critical/high findings (Semgrep + CodeQL)
- [ ] DAST: 0 critical/high findings (OWASP ZAP)
- [ ] Dependency scan: 0 critical/high (Snyk + npm audit)
- [ ] Secret scan: 0 findings (TruffleHog + custom patterns)
- [ ] Penetration test: Completed [YYYY-MM-DD], [N] critical, [N] medium (fixed)
- [ ] RLS verification: Automated test suite passing
- [ ] CSP: Report-only mode verified, no violations
- [ ] Security headers: HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy
- [ ] Rate limiting: Configured and tested ([XXX] req/min/user)

### Gate G: Operational Readiness
- [ ] Runbooks: All [N] scenarios documented and reviewed
- [ ] Alerting: PagerDuty rules configured for SEV-1/2
- [ ] Dashboards: Grafana dashboards for golden signals
- [ ] Log aggregation: Structured JSON logs to [Loki/Datadog/CloudWatch]
- [ ] Tracing: OpenTelemetry to [Tempo/Jaeger] (100% sample rate errors)
- [ ] Backup verified: PITR restore test [YYYY-MM-DD] (RTO [XX]min, RPO [XX]min)
- [ ] Capacity: Load tested at [X]x expected ([NNN] concurrent/[unit])
- [ ] Feature flags: All configured with kill switches
- [ ] Rollback procedure: Documented and tested (feature flag + DB migration down)

### Gate H: Compliance & Legal
- [ ] DPIA: Completed and approved (if processing personal data)
- [ ] DPA: Signed with all subprocessors ([list vendors])
- [ ] Privacy Policy: Updated for v[Version] features
- [ ] Terms of Service: Updated
- [ ] Cookie Policy: Compliant (necessary only, no tracking)
- [ ] Accessibility Statement: Published
- [ ] Security.txt: Configured at `/.well-known/security.txt`
- [ ] Subprocessor list: Published and current
- [ ] [Regulation-specific]: [GDPR Art. 30 records / HIPAA BAA / PCI DSS AoC / SOC 2]

---

## Release Process

### Step 1: Release Branch Creation (T-7 days)
- [ ] Branch `release/vX.Y.Z` created from `main`
- [ ] Version bumped in `package.json` ([X.Y.Z])
- [ ] CHANGELOG.md updated with release notes
- [ ] Release PR opened: #[PR number]
- [ ] All CI checks passing on release branch

### Step 2: Staging Deployment (T-3 days)
- [ ] Deploy to `[staging].[domain]`
- [ ] Smoke tests pass (automated + manual)
- [ ] Stakeholder demo completed ([YYYY-MM-DD])
- [ ] Beta user feedback incorporated ([N] fixes)
- [ ] Performance baseline captured

### Step 3: Pre-Production Checklist (T-1 day)
- [ ] Database migration reviewed: `[YYYYMMDD_release_vX_Y_Z.sql]` (expand-only)
- [ ] Migration tested on production clone (snapshot)
- [ ] Migration rollback script verified
- [ ] Feature flags: `[ff_feature]` OFF, `[ff_kill_feature]` OFF
- [ ] Secrets rotated: [List: Supabase service role, Stripe webhook secret, etc.]
- [ ] CDN cache purge scheduled
- [ ] On-call engineer briefed ([Name])
- [ ] Status page maintenance window scheduled ([YYYY-MM-DD HH:MM-HH:MM UTC])

### Step 4: Production Deployment (T-0)
- [ ] Merge release PR #[PR number] to `main` (squash merge)
- [ ] Tag `vX.Y.Z` pushed
- [ ] [Vercel/Netlify/AWS] production deployment triggered automatically
- [ ] Supabase migration applied via CLI ([YYYY-MM-DD HH:MM UTC])
- [ ] Migration completed successfully ([HH:MM UTC])
- [ ] Feature flag `[ff_feature]` enabled to 5% (canary)
- [ ] Canary monitoring: Error rate [X.XX]%, [key metric] p99 [XXX]ms
- [ ] Canary ramp: 5% → 25% ([HH:MM]) → 50% ([HH:MM]) → 100% ([HH:MM])
- [ ] All metrics green at 100%

### Step 5: Post-Deployment Verification (T+30 min)
- [ ] Smoke tests pass on production
- [ ] Real-user monitoring: LCP [X.X]s, INP [XXX]ms, CLS [X.XX]
- [ ] Error rate: < [X]% (target < [Y]%)
- [ ] Database connections: Normal
- [ ] [Product-specific metrics]: Normal
- [ ] Support team notified of launch
- [ ] Status page updated: "Operational"

### Step 6: Release Communication (T+1 hour)
- [ ] Release notes published: [URL]
- [ ] Blog post: "[Title]" scheduled/published
- [ ] Email to [beta users / all users]: Sent
- [ ] Social media: Announcement scheduled
- [ ] Internal Slack #[channel]: Posted

### Step 7: Post-Release Monitoring (T+24 hours)
- [ ] Error rate stable < [X]%
- [ ] No SEV-1/2 incidents
- [ ] Core Web Vitals within targets
- [ ] User feedback: [Positive/Neutral/Negative] (NPS [XX] in first 24h)
- [ ] Support ticket volume: [Normal/Elevated]
- [ ] Database performance: Normal

### Step 8: Release Retrospective (T+7 days)
- [ ] Retrospective scheduled: [YYYY-MM-DD]
- [ ] Action items tracked in [Linear/Jira/GitHub Projects]
- [ ] Metrics review: Adoption, performance, errors
- [ ] Process improvements documented

---

## Rollback Plan

### Trigger Conditions
- [ ] Error rate > [5]% for [5] minutes
- [ ] SEV-1 incident (data loss, auth bypass, payment failure)
- [ ] Core Web Vitals degraded > 2x target for 15 minutes
- [ ] Database migration failure
- [ ] [Product-specific trigger]

### Rollback Steps

#### 1. Immediate (0-2 min): Kill Switch
- [ ] Disable feature flag `[ff_feature]` (kill switch)
  - Command: `[vercel env add FF_FEATURE false --production]` or `[kubectl set env deployment/app FF_FEATURE=false]`
  - Effect: Users see "[Feature coming soon / Maintenance page]", no data loss

#### 2. Short-term (2-10 min): Revert Deployment
- [ ] If kill switch insufficient, revert deployment
  - Command: `[vercel rollback [deployment-url] --token=$VERCEL_TOKEN]` or `[kubectl rollout undo deployment/app]`
  - Effect: Previous version served, zero downtime

#### 3. Database Rollback (10-30 min): If Migration Caused Issue
- [ ] If expand-only migration: Run down migration
  - Command: `[supabase db reset --linked --migration-down YYYYMMDD_release_vX_Y_Z]`
- [ ] If breaking migration: Point-in-time recovery
  - Command: `[supabase restore --pitr 'YYYY-MM-DD HH:MM:SS UTC']`
  - Note: Verify RTO/RPO targets

#### 4. Communication
- [ ] Update status page
- [ ] Notify on-call
- [ ] Post to #incidents

### Rollback Verification
- [ ] Feature disabled / previous version serving
- [ ] Error rate returning to baseline
- [ ] No data inconsistency (verify with audit logs)
- [ ] Users notified via in-app banner

---

## Sign-Off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Release Manager | | | |
| Engineering Lead | | | |
| Security Lead | | | |
| Product Lead | | | |
| QA Lead | | | |
| DevOps Lead | | | |
| Legal/Compliance | | | |

---

## Release Artifacts
- [ ] Git tag: `vX.Y.Z` (signed)
- [ ] GitHub Release: [URL]
- [ ] CHANGELOG.md: Updated
- [ ] Docker images: `[org/app:vX.Y.Z]`, `[org/worker:vX.Y.Z]`
- [ ] SBOM: Generated (Syft) and attached to release
- [ ] Release report: Generated via `scripts/release-report.py --version X.Y.Z --format markdown`

---

*Checklist template from: `references/templates.md` — Release Checklist Template*
*Customized for: [Product Name] v[Version]*