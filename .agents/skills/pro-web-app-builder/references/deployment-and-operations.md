# Deployment and Operations Standards

## Deployment Strategy

### Environments
| Environment | Purpose | Data | Access | Deployment Trigger |
|-------------|---------|------|--------|-------------------|
| **Local** | Development | Synthetic / anonymized | Developer | Manual |
| **Preview** | PR validation | Synthetic / subset | Team + stakeholders | Auto on PR |
| **Staging** | Integration testing | Production-like (anonymized) | Team + QA | Auto on main |
| **Production** | Live customers | Real | Restricted | Manual (tag/release) |

### Deployment Patterns
- **Blue/Green** — Two identical production environments; switch traffic atomically; instant rollback
- **Canary** — Route small % of traffic to new version; monitor; gradually increase; automated rollback on metrics
- **Rolling** — Replace instances incrementally; suitable for stateless services with backward-compatible APIs
- **Feature Flags** — Deploy code dark; enable per user/segment/percentage; kill switch per feature

### Pre-Deployment Checklist (Automated in CI)
- [ ] All quality gates (A-H) passing
- [ ] Database migrations tested up/down on staging copy
- [ ] Bundle size within budgets
- [ ] Dependency audit clean (no critical/unpatched)
- [ ] Container image scanned (vulnerabilities, malware, secrets)
- [ ] SBOM generated and stored
- [ ] Release notes generated from conventional commits
- [ ] Rollback plan documented and tested

## Infrastructure as Code

### Principles
- **Declarative** — Desired state in code; drift detection and remediation
- **Versioned** — All infra in Git; changes via PR; history = audit trail
- **Modular** — Reusable modules for networking, compute, data, security
- **Environment Parity** — Same modules, different parameters per env
- **Secrets Out of Band** — Never in code; injected at deploy time from secret manager

### Tooling Standards
- **Terraform/OpenTofu** for cloud infrastructure (AWS, GCP, Azure, Cloudflare, Vercel, etc.)
- **Kubernetes** manifests (Kustomize/Helm) for container orchestration
- **Policy as Code** — OPA/Rego for guardrails (no public S3, encryption required, tagging enforced)
- **Drift Detection** — Scheduled runs; alert on drift; auto-remediate where safe

### Module Structure
```
infra/
├── modules/
│   ├── networking/       # VPC, subnets, NAT, DNS, CDN, WAF
│   ├── compute/          # K8s clusters, serverless, VMs, edge
│   ├── data/             # Postgres, Redis, OpenSearch, object storage
│   ├── security/         # IAM, KMS, secrets, certs, security groups
│   └── observability/    # Logging, metrics, traces, alerts, dashboards
├── environments/
│   ├── local/            # Kind, localstack, docker-compose
│   ├── preview/          # Per-PR ephemeral (optional)
│   ├── staging/
│   └── production/
└── bootstrap/            # Root resources (state backend, org policies)
```

## Release Management

### Versioning
- **Semantic Versioning** (MAJOR.MINOR.PATCH) for user-facing products
- **CalVer** (YYYY.MM.MICRO) for internal/platform products
- **Git Tags** — `v1.2.3` or `2024.01.15` signed; annotated with changelog link

### Release Process
1. **Prepare** — `main` branch passes all gates; version bump PR merged
2. **Tag** — Signed tag pushed; CI builds release artifacts (container images, bundles, SBOM)
3. **Stage** — Deploy to staging; run smoke tests; validate critical paths
4. **Approve** — Release manager + on-call approve (or auto-approve for patch)
5. **Deploy** — Execute deployment strategy (canary/blue-green); monitor golden signals
6. **Verify** — Post-deploy smoke tests; error rate / latency / business metrics check
7. **Complete** — Mark release done; update status page; notify stakeholders
8. **Monitor** — Elevated monitoring for 30-60 min; on-call watches

### Rollback Procedure
- **Automated** — Trigger on: error rate > threshold, latency p99 > threshold, business metric anomaly, manual trigger
- **Time Target** — < 5 minutes from decision to traffic switched
- **Data Safety** — Migrations must be backward-compatible or have explicit down migration tested
- **Communication** — Status page update; Slack/Teams notification; incident channel if user-impacting

## Observability

### Four Golden Signals (Per Service)
| Signal | Target | Alert Threshold |
|--------|--------|-----------------|
| **Latency** | p50 < 100ms, p99 < 500ms (API) | p99 > 1s for 5m |
| **Traffic** | RPS per endpoint | Drop > 50% from baseline |
| **Errors** | < 0.1% (5xx) | > 1% for 2m |
| **Saturation** | CPU < 70%, Memory < 80%, Disk < 80% | > 85% for 10m |

### Three Pillars
1. **Metrics** — Prometheus/OpenTelemetry; RED (Rate, Errors, Duration) + USE (Utilization, Saturation, Errors)
2. **Logs** — Structured JSON; correlation IDs; sampling for high-volume; PII redaction; retention 30d hot / 1yr cold
3. **Traces** — OpenTelemetry; 100% sampling for errors; 10-20% for success; W3C tracecontext propagation

### Alerting Principles
- **Actionable** — Every alert has a runbook; no "informational" alerts paging
- **Routed** — Tier 1 (page), Tier 2 (ticket), Tier 3 (log only) based on user impact
- **Deduplicated** — Group related alerts; single notification per incident
- **Context-Rich** — Include: service, environment, runbook link, dashboard link, recent deployments
- **Tested** — Alert firing tested in staging; fire drills quarterly

### Dashboards (Per Service)
- **Overview** — Golden signals + business metrics (signups, revenue, active users)
- **Deep Dive** — Per-endpoint latency/error breakdown; dependency health
- **Capacity** — Resource utilization trends; scaling events; cost
- **Deployment** — Deploy frequency, lead time, change failure rate, MTTR (DORA metrics)

## Incident Response

### Severity Levels
| Level | Definition | Response | Communication |
|-------|------------|----------|---------------|
| **SEV-1** | Critical user impact (data loss, payment down, auth down, security breach) | Immediate page; all hands; war room | Status page + customer comms within 15m; exec notification |
| **SEV-2** | Major degradation (slow checkout, partial outage, SLA breach risk) | Page on-call; team responds in 15m | Status page within 30m; stakeholder update hourly |
| **SEV-3** | Minor issue (non-critical feature broken, cosmetic, internal tool) | Ticket; next business day | Internal only; no status page |
| **SEV-4** | Low priority (enhancement, tech debt, documentation) | Backlog | N/A |

### Incident Lifecycle
1. **Detect** — Alert, user report, synthetic monitor, log anomaly
2. **Triage** — Assign severity, incident commander, scribe; create incident channel
3. **Mitigate** — Apply workaround/rollback/feature flag; restore user impact
4. **Resolve** — Root cause fix deployed; verify recovery
5. **Close** — Incident review scheduled; metrics recorded
6. **Learn** — Blameless postmortem (within 5 business days); action items tracked

### Postmortem Template
```
Incident: [ID] [Title] [Date] [Duration] [Severity]
Impact: [User-facing description; numbers affected; revenue/data impact]
Timeline: [Key events with timestamps; detection → mitigation → resolution]
Root Cause: [5 Whys; contributing factors]
What Went Well: [Detection, mitigation, communication successes]
What Could Improve: [Gaps in monitoring, runbooks, architecture, process]
Action Items: [Owner | Ticket | Due Date | Description]
```

## Capacity Planning

### Scaling Triggers
- **Horizontal** — CPU > 70% for 10m, RPS > 80% capacity, queue depth > threshold
- **Vertical** — Memory pressure, connection pool exhaustion, single-thread bottleneck
- **Scheduled** — Known traffic patterns (Black Friday, product launch, month-end)

### Load Testing
- **Frequency** — Pre-major-release; quarterly baseline; post-architecture-change
- **Scenarios** — Steady state, ramp-up, spike, soak (8h), failure injection
- **Metrics** — Latency percentiles, error rate, throughput, resource utilization, cost
- **Regression** — Compare against baseline; fail if p99 latency > 20% regression

## Security Operations

### Vulnerability Management
- **Container Scans** — Every build; block critical/high on deploy
- **Dependency Scans** — Daily; PR checks; auto-PR for patch updates
- **Infrastructure Scans** — Weekly; drift detection; compliance benchmarks (CIS)
- **Penetration Testing** — Annual external; quarterly internal; bug bounty continuous

### Secret Rotation
| Secret Type | Rotation Frequency | Automation |
|-------------|-------------------|------------|
| Database passwords | 90 days | Automated (cloud managed) |
| API keys (internal) | 180 days | Semi-automated (PR + deploy) |
| TLS certificates | 90 days (Let's Encrypt) / 1yr | Fully automated (ACME) |
| Signing keys | 1 year | Manual with ceremony |
| Encryption keys (KMS) | Per policy (auto-rotation) | Cloud provider managed |

### Access Reviews
- **Quarterly** — Production access list; admin roles; service accounts
- **On Change** — Role change, team change, departure (immediate revocation)
- **Annual** — Least privilege audit; remove unused permissions

## Backup and Disaster Recovery

### RPO/RTO Targets (Define Per Product)
| Tier | RPO | RTO | Example |
|------|-----|-----|---------|
| **Critical** | < 1 min | < 15 min | Payments, auth, core transactions |
| **High** | < 1 hour | < 1 hour | User data, content, analytics |
| **Standard** | < 24 hours | < 4 hours | Logs, cached data, non-critical |

### Backup Strategy
- **Database** — Point-in-time recovery (PITR) + daily full + WAL archiving; cross-region replica
- **Object Storage** — Versioning + cross-region replication; lifecycle to cold storage
- **Configuration** — Git (infra) + secret manager (secrets) + docs (runbooks)
- **Code** — Git (multiple remotes) + artifact registry (container images)

### Restore Testing
- **Monthly** — Restore staging from production backup; validate data integrity
- **Quarterly** — Full DR drill: failover to secondary region; run smoke tests; measure actual RTO/RPO
- **Annual** — Tabletop exercise with extended team; simulate ransomware, region loss, provider outage

## Cost Management

### FinOps Practices
- **Tagging** — Every resource: `environment`, `team`, `product`, `cost-center`, `owner`
- **Budgets** — Per team/product; alerts at 50%, 80%, 100% of monthly budget
- **Rightsizing** — Weekly recommendations; auto-apply for dev/staging; manual approval for prod
- **Commitments** — Reserved instances / savings plans for steady-state; review quarterly
- **Anomaly Detection** — Daily cost spike alerts; investigate within 24h

### Optimization Checklist
- [ ] Delete unattached disks, unused IPs, old snapshots, idle load balancers
- [ ] Enable S3 Intelligent-Tiering / lifecycle rules
- [ ] Right-size databases (instance class, storage type, read replicas)
- [ ] Use spot/preemptible for fault-tolerant batch workloads
- [ ] Consolidate monitoring/observability (avoid duplicate agents)
- [ ] Review data transfer costs (cross-AZ, cross-region, CDN)

## Runbooks (Required Per Service)

### Standard Runbook Sections
1. **Service Overview** — Purpose, dependencies, SLAs, ownership
2. **Architecture Diagram** — Components, data flows, failure domains
3. **Common Alerts** — Alert name, meaning, diagnosis steps, mitigation
4. **Deployment** — How to deploy, rollback, canary, feature flags
5. **Scaling** — How to scale up/down; limits; manual override
6. **Data Operations** — Backup/restore, PITR, schema changes, data fixes
7. **Security** — Cert rotation, key rotation, access grants/revokes
8. **Incident Scenarios** — Top 5 failure modes with step-by-step response
9. **Contacts** — On-call, team lead, dependencies, vendor support
10. **Changelog** — Runbook version history

### Runbook Quality Gates
- [ ] Exists for every production service
- [ ] Tested in staging (fire drill) quarterly
- [ ] Updated within 5 business days of architecture change
- [ ] Linked from every alert
- [ ] Reviewed annually by team + SRE

## Change Management

### Change Categories
| Category | Risk | Approval | Window |
|----------|------|----------|--------|
| **Standard** | Low (pre-approved, documented, automated) | Auto | Anytime |
| **Normal** | Medium (new feature, config change, scaling) | Team lead + on-call | Business hours |
| **Emergency** | High (hotfix, security patch, incident mitigation) | On-call + manager | Anytime |
| **Major** | Very High (architecture, data migration, provider change) | RFC + architecture review + director | Planned window |

### Change Process
1. **Request** — Change ticket with: description, risk assessment, rollback plan, test evidence
2. **Review** — Peer review; security review if data/auth/infra; capacity review if scaling
3. **Approve** — Per category approvers; documented in ticket
4. **Schedule** — In change calendar; blackout dates respected (major launches, holidays)
5. **Execute** — Follow runbook; record steps; verify success criteria
6. **Close** — Post-implementation review; update docs; resolve ticket

## Compliance Operations

### Evidence Collection (Continuous)
- **Access Logs** — Centralized; immutable; queryable; retention per policy
- **Change Records** — Every production change tracked; linked to ticket/PR
- **Vulnerability Scans** — Reports stored; remediation tracked
- **Incident Records** — Postmortems; action item completion evidence
- **Access Reviews** — Signed attestations; exception tracking
- **Backup Restore Tests** — Reports with measured RPO/RTO

### Audit Readiness
- **Quarterly** — Internal audit prep; evidence package updated
- **On-Demand** — Evidence export automation for common requests (SOC 2, ISO, PCI, HIPAA)
- **Continuous** — Compliance dashboard showing control implementation status