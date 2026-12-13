# Incident Runbook: Real-time Collaboration Sync Failure

## Metadata
- **Service**: Team Workspace Collaboration Platform
- **Component**: Real-time Collaboration (Yjs + Hocuspocus + Supabase Realtime)
- **Severity**: SEV-2 (Major functionality degraded)
- **Owner**: Platform Team
- **Last Updated**: 2024-04-15
- **Version**: 1.0.0
- **Related ADR**: ADR-012 (Real-time Collaboration Architecture)

---

## Overview

### What This Covers
This runbook addresses **sync failures in real-time collaborative editing**, including:
- WebSocket connection failures to Hocuspocus server
- Yjs document state divergence between clients
- Supabase Realtime presence/awareness failures
- High sync latency (>500ms p99)
- Offline queue overflow (>1,000 operations)

### What This Does NOT Cover
- Database connection failures (see `database-connection-failure.md`)
- Authentication/authorization issues (see `auth-failure.md`)
- CDN/static asset failures (see `cdn-failure.md`)
- Payment processing failures (see `payment-failure.md`)

---

## Architecture Context

```
┌─────────────┐     WebSocket      ┌─────────────┐
│  Client A   │◄──────────────────►│  Hocuspocus │
│  (Yjs Doc)  │   (y-websocket)    │  Server     │
└─────────────┘                     └──────┬──────┘
       ▲                                    │
       │ HTTP (REST)                        │ Postgres Changes
       ▼                                    ▼
┌─────────────┐                     ┌─────────────┐
│  Next.js    │                     │  Supabase   │
│  API Routes │                     │  PostgreSQL │
│  (Auth,     │                     │  (Source of │
│   Perms)    │                     │   Truth)    │
└─────────────┘                     └─────────────┘
       ▲                                    ▲
       │                                    │
       │           WebSocket               │
       └────────────────────────────────────┘
                    ▲
                    │
            ┌───────┴───────┐
            │  Supabase     │
            │  Realtime     │
            │  (Presence,   │
            │   Awareness)  │
            └───────────────┘
```

### Key Components
| Component | Technology | Purpose |
|-----------|------------|---------|
| CRDT Engine | Yjs | Conflict-free replicated data type for document sync |
| WebSocket Server | Hocuspocus (y-websocket) | Real-time document synchronization |
| Presence/Awareness | Supabase Realtime | Cursors, selections, online status |
| Persistence | Supabase PostgreSQL | Source of truth for document content |
| Editor | ProseMirror + y-prosemirror | Rich text editing with collaborative bindings |

---

## Symptoms & Detection

### Automated Alerts (PagerDuty → #incidents)
| Alert Name | Query | Threshold | Severity |
|------------|-------|-----------|----------|
| `collab-sync-latency-p99` | `histogram_quantile(0.99, rate(collab_sync_latency_seconds_bucket[5m]))` | > 0.5s | SEV-2 |
| `collab-websocket-connections` | `sum(collab_active_websockets)` | > 8,000 | SEV-2 |
| `collab-save-failures` | `rate(collab_save_failures_total[5m])` | > 0 | SEV-1 |
| `collab-offline-queue-size` | `max(collab_offline_queue_operations)` | > 1,000 | SEV-2 |
| `collab-conflict-errors` | `rate(collab_conflict_resolution_errors_total[5m])` | > 0 | SEV-1 |

### User-Reported Symptoms
- "Changes not appearing for other users"
- "Cursors/presence not showing"
- "Document loading indefinitely"
- "Lost edits after reconnect"
- "Conflict resolution errors in console"

### Dashboard Checks
1. **Grafana: Collaboration Overview** → `collab-sync-latency`, `collab-active-connections`
2. **Supabase Dashboard** → Realtime → Active connections, message throughput
3. **Hocuspocus Metrics** → `/metrics` endpoint → `hocuspocus_documents_active`, `hocuspocus_sync_duration_seconds`

---

## Triage Decision Tree

```
START: Alert fires or user reports sync issue
│
├─► Is sync latency p99 > 500ms?
│   ├─ YES → Go to "High Sync Latency" (Section A)
│   └─ NO → Continue
│
├─► Are WebSocket connections > 8,000 or dropping?
│   ├─ YES → Go to "WebSocket Connection Storm" (Section B)
│   └─ NO → Continue
│
├─► Are document save failures > 0?
│   ├─ YES → Go to "Persistence Failure" (Section C)
│   └─ NO → Continue
│
├─► Is offline queue > 1,000 operations?
│   ├─ YES → Go to "Offline Queue Overflow" (Section D)
│   └─ NO → Continue
│
├─► Are conflict resolution errors > 0?
│   ├─ YES → Go to "Conflict Resolution Failure" (Section E)
│   └─ NO → Continue
│
├─► Is presence/awareness not updating?
│   ├─ YES → Go to "Presence Failure" (Section F)
│   └─ NO → Continue
│
└─► UNKNOWN: Escalate to Platform Team lead
    Create SEV-2 incident, page on-call
```

---

## Diagnostic Procedures

### Common Diagnostic Commands

```bash
# Check Hocuspocus health
curl -f https://hocuspocus.teamworkspace.app/health

# Check Hocuspocus metrics
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_

# Check Supabase Realtime status
curl -f https://api.supabase.com/v1/projects/<project-ref>/realtime/status \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE"

# Check active WebSocket connections (Hocuspocus)
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_connections_active

# Check document sync status for specific doc
curl -f "https://api.teamworkspace.app/api/documents/<doc-id>/sync-status" \
  -H "Authorization: Bearer $SERVICE_TOKEN"

# Check recent errors in logs
# Loki query: {service="hocuspocus"} |= "error" | json | level="error"
# Loki query: {service="nextjs"} |= "collab" | json | level="error"
```

### Key Metrics to Check
| Metric | Healthy | Degraded | Critical |
|--------|---------|----------|----------|
| Sync latency p99 | < 100ms | 100-500ms | > 500ms |
| Active WS connections | < 5,000 | 5,000-8,000 | > 8,000 |
| Save failure rate | 0 | 0 | > 0 |
| Offline queue size | < 100 | 100-1,000 | > 1,000 |
| Conflict errors | 0 | 0 | > 0 |
| Presence update latency | < 50ms | 50-200ms | > 200ms |

---

## Remediation Procedures

### Section A: High Sync Latency (>500ms p99)

#### A1: Check Hocuspocus Server Load
```bash
# CPU/Memory
ssh hocuspocus-prod "top -bn1 | head -20"
ssh hocuspocus-prod "free -h"

# Connection count
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_connections_active
```

**If CPU > 80% or Memory > 85%:**
→ Scale Hocuspocus horizontally (add replica)
```bash
# Railway/Render: scale deployment
railway scale hocuspocus --replicas 3
# Or Kubernetes:
kubectl scale deployment hocuspocus --replicas=3 -n production
```

#### A2: Check Redis Adapter (if using horizontal scaling)
```bash
# Redis memory
redis-cli -h redis-prod INFO memory | grep used_memory_human

# Redis latency
redis-cli -h redis-prod --latency-history -i 1
```

**If Redis memory > 80% or latency > 10ms:**
→ Scale Redis or increase `maxmemory-policy` to `allkeys-lru`

#### A3: Check Network Latency
```bash
# From client region to Hocuspocus
# Use synthetic monitoring or:
ping -c 10 hocuspocus.teamworkspace.app
```

**If network latency > 100ms:**
→ Check CDN/edge routing, consider regional Hocuspocus deployment

#### A4: Check Document Size
```bash
# Query large documents
psql -h supabase-prod -c "
  SELECT id, octet_length(yjs_state) as size_bytes
  FROM documents
  WHERE octet_length(yjs_state) > 5000000
  ORDER BY size_bytes DESC
  LIMIT 10;
"
```

**If documents > 5MB:**
→ Enforce 10MB limit, suggest splitting, implement document archiving

#### A5: Check Yjs Garbage Collection
```bash
# Hocuspocus GC config
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_gc
```

**If GC not running or backlog growing:**
→ Restart Hocuspocus to trigger GC, verify `gcInterval` config (default 60s)

---

### Section B: WebSocket Connection Storm (>8,000 connections or dropping)

#### B1: Identify Connection Pattern
```bash
# Connection count by IP
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_connections_by_ip

# Connection count by user
curl -s https://hocuspocus.teamworkspace.app/metrics | grep hocuspocus_connections_by_user
```

#### B2: Check for Abuse/Bot Traffic
```bash
# Top IPs by connection count
# Loki query: {service="hocuspocus"} | json | ip=~".*" | stats count by ip | sort desc | head 20
```

**If single IP > 100 connections:**
→ Block IP at WAF/Cloudflare
```bash
# Cloudflare API
curl -X POST "https://api.cloudflare.com/client/v4/zones/<zone-id>/firewall/access_rules/rules" \
  -H "Authorization: Bearer $CF_TOKEN" \
  -d '{"mode":"block","configuration":{"target":"ip","value":"<abusive-ip>"},"notes":"Collab connection abuse"}'
```

#### B3: Check Connection Limits
```bash
# Hocuspocus config
grep -A 10 "connectionLimit" /etc/hocuspocus/config.yaml
```

**Default limits:**
- `maxConnectionsPerIP: 10`
- `maxConnectionsPerUser: 5`
- `maxTotalConnections: 10000`

**If limits too low:**
→ Increase in config, restart Hocuspocus

#### B4: Check for Reconnect Loops
```bash
# Client-side reconnect attempts
# Loki: {service="nextjs"} |= "reconnect" | json | level="warn"
```

**If clients reconnecting rapidly:**
→ Check exponential backoff implementation (should be 1s, 2s, 4s, 8s, max 30s)
→ Fix client to respect `Retry-After` header

---

### Section C: Persistence Failure (Save failures > 0)

#### C1: Check Database Connectivity
```bash
# From Hocuspocus server
psql -h supabase-prod -c "SELECT 1"

# Check connection pool
psql -h supabase-prod -c "
  SELECT count(*) as active_connections,
         max(now() - query_start) as longest_query
  FROM pg_stat_activity
  WHERE state = 'active';
"
```

#### C2: Check Save Operation Errors
```bash
# Loki: {service="hocuspocus"} |= "save" | json | level="error"
# Look for: connection refused, timeout, deadlock, constraint violation
```

#### C3: Check Database Locks
```bash
psql -h supabase-prod -c "
  SELECT blocked_locks.pid AS blocked_pid,
         blocked_activity.usename AS blocked_user,
         blocking_locks.pid AS blocking_pid,
         blocking_activity.usename AS blocking_user,
         blocked_activity.query AS blocked_statement,
         blocking_activity.query AS current_statement_in_blocking_process
  FROM pg_catalog.pg_locks blocked_locks
  JOIN pg_catalog.pg_stat_activity blocked_activity ON blocked_activity.pid = blocked_locks.pid
  JOIN pg_catalog.pg_locks blocking_locks ON blocking_locks.locktype = blocked_locks.locktype
  AND blocking_locks.database IS NOT DISTINCT FROM blocked_locks.database
  AND blocking_locks.relation IS NOT DISTINCT FROM blocked_locks.relation
  AND blocking_locks.page IS NOT DISTINCT FROM blocked_locks.page
  AND blocking_locks.tuple IS NOT DISTINCT FROM blocked_locks.tuple
  AND blocking_locks.virtualxid IS NOT DISTINCT FROM blocked_locks.virtualxid
  AND blocking_locks.transactionid IS NOT DISTINCT FROM blocked_locks.transactionid
  AND blocking_locks.classid IS NOT DISTINCT FROM blocked_locks.classid
  AND blocking_locks.objid IS NOT DISTINCT FROM blocked_locks.objid
  AND blocking_locks.objsubid IS NOT DISTINCT FROM blocked_locks.objsubid
  AND blocking_locks.pid != blocked_locks.pid
  JOIN pg_catalog.pg_stat_activity blocking_activity ON blocking_activity.pid = blocking_locks.pid
  WHERE NOT blocked_locks.granted;
"
```

#### C4: Check Disk Space
```bash
# Supabase dashboard or:
psql -h supabase-prod -c "SELECT pg_size_pretty(pg_database_size(current_database()));"
```

**If disk > 85%:**
→ Trigger Supabase storage expansion, clean old snapshots

#### C5: Manual Document Save (Emergency)
```bash
# Force save specific document
curl -X POST "https://hocuspocus.teamworkspace.app/api/documents/<doc-id>/force-save" \
  -H "Authorization: Bearer $HOCUSPOCUS_ADMIN_TOKEN"
```

---

### Section D: Offline Queue Overflow (>1,000 operations)

#### D1: Identify Affected Users
```bash
# Query offline queue sizes
# Loki: {service="nextjs"} |= "offlineQueue" | json | queueSize > 1000
```

#### D2: Check Reconnect Logic
```bash
# Verify client reconnects properly
# Check: y-websocket reconnect, awareness reconnect, Supabase Realtime reconnect
```

#### D3: Force Sync for Affected Users
```bash
# Client-side: Call ydoc.destroy() then reload document
# Or: Clear offline queue manually in devtools
# localStorage.removeItem('yjs-offline-queue-<doc-id>')
```

#### D4: Increase Queue Limits (Temporary)
```bash
# Update client config
# maxOfflineOperations: 5000 (default 1000)
# Deploy hotfix if needed
```

---

### Section E: Conflict Resolution Failure (Errors > 0)

#### E1: Check Error Details
```bash
# Loki: {service="hocuspocus"} |= "conflict" | json | level="error"
# Loki: {service="nextjs"} |= "Yjs" | json | level="error"
```

#### E2: Common Conflict Errors
| Error | Cause | Resolution |
|-------|-------|------------|
| `Y.Doc already has a different clientID` | ClientID collision | Regenerate clientID on load |
| `Transaction not found` | State divergence | Force full resync |
| `Invalid update message` | Corrupted WebSocket frame | Reconnect client |
| `Awareness state conflict` | Presence collision | Clear awareness, reconnect |

#### E3: Force Resync Procedure
```bash
# 1. Disconnect all clients from document
curl -X POST "https://hocuspocus.teamworkspace.app/api/documents/<doc-id>/disconnect-all" \
  -H "Authorization: Bearer $HOCUSPOCUS_ADMIN_TOKEN"

# 2. Verify document state in DB
psql -h supabase-prod -c "SELECT * FROM documents WHERE id = '<doc-id>';"

# 3. Clients will reconnect and sync from server state
```

---

### Section F: Presence/Awareness Failure

#### F1: Check Supabase Realtime Status
```bash
# Supabase Realtime health
curl -f "https://<project-ref>.supabase.co/realtime/v1/health" \
  -H "apikey: $SUPABASE_ANON_KEY"

# Active presence channels
curl -f "https://api.supabase.com/v1/projects/<project-ref>/realtime/channels" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE"
```

#### F2: Check RLS Policies on Realtime
```sql
-- Verify realtime publication includes presence tables
SELECT * FROM pg_publication_tables WHERE pubname = 'supabase_realtime';

-- Check RLS on presence tables
SELECT * FROM pg_policies WHERE tablename IN ('presence', 'awareness');
```

#### F3: Check Client Awareness Code
```bash
# Verify client connects to presence channel
# Loki: {service="nextjs"} |= "presence" | json | level="error"

# Common issues:
# - Missing Supabase Realtime subscription
# - RLS blocking presence updates
# - Channel name mismatch (should be `doc:<doc-id>:presence`)
```

#### F4: Restart Supabase Realtime (Last Resort)
```bash
# Via Supabase dashboard or CLI
supabase realtime restart --project-ref <project-ref>
```

---

## Escalation Path

| Time Elapsed | Action | Owner |
|--------------|--------|-------|
| 0 min | Alert fires, on-call paged | On-call Engineer |
| 5 min | Triage complete, section identified | On-call Engineer |
| 15 min | Initial mitigation applied | On-call Engineer |
| 30 min | If not resolved → Escalate to Platform Lead | Platform Lead |
| 60 min | If not resolved → Escalate to Engineering Director | Eng Director |
| 120 min | If not resolved → SEV-1, War room | All Hands |

### Escalation Contacts
- **Platform Lead**: Alex Rivera (alex@teamworkspace.app, PagerDuty)
- **Engineering Director**: Jordan Kim (jordan@teamworkspace.app, PagerDuty)
- **Supabase Support**: support@supabase.io (Enterprise plan)
- **Hocuspocus Support**: support@hocuspocus.dev (if licensed)

---

## Post-Incident Actions

### Required Within 24 Hours
- [ ] Create incident record in Linear/Incident.io
- [ ] Capture timeline (alerts, actions, communications)
- [ ] Collect metrics screenshots (Grafana, Loki, Supabase)
- [ ] Document root cause (use 5 Whys)
- [ ] Identify action items with owners and due dates

### Required Within 7 Days
- [ ] Conduct blameless postmortem meeting
- [ ] Publish postmortem to internal wiki
- [ ] Implement preventive action items
- [ ] Update this runbook if gaps found
- [ ] Update monitoring/alerting if detection was slow

### Postmortem Template
```markdown
# Incident Postmortem: [INC-XXXX] - Collaboration Sync Failure

## Summary
- **Date**: YYYY-MM-DD
- **Duration**: XX minutes
- **Severity**: SEV-2
- **Impact**: X users affected, Y documents with sync issues

## Timeline
- HH:MM - Alert fired: [alert name]
- HH:MM - On-call acknowledged
- HH:MM - Root cause identified: [cause]
- HH:MM - Mitigation applied: [action]
- HH:MM - Service restored

## Root Cause
[5 Whys analysis]

## Action Items
| Action | Owner | Due Date | Tracking |
|--------|-------|----------|----------|
| [Action 1] | [Owner] | [Date] | [Linear ticket] |
| [Action 2] | [Owner] | [Date] | [Linear ticket] |

## Lessons Learned
- What went well?
- What didn't go well?
- What got lucky?
```

---

## Related Runbooks
- `database-connection-failure.md` - If Supabase PostgreSQL is unreachable
- `auth-failure.md` - If JWT/WebSocket auth failing
- `websocket-capacity.md` - For planned capacity increases
- `supabase-realtime-failure.md` - For broader Realtime issues

---

## References
- [ADR-012: Real-time Collaboration Architecture](sample-adr.md)
- [Hocuspocus Documentation](https://hocuspocus.dev/docs)
- [Yjs Documentation](https://docs.yjs.dev/)
- [Supabase Realtime Docs](https://supabase.com/docs/guides/realtime)
- [Team Workspace Data Model & Privacy Map](sample-data-model.md) (`architecture/system-overview.md` in target project)

---

## Changelog
| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2024-04-15 | Alex Rivera | Initial version |