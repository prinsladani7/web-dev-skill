# ADR-012: Real-time Collaboration Architecture

## Status
Accepted

## Context
We need to implement real-time collaborative editing for documents in Team Workspace. Multiple users must be able to edit the same document simultaneously with changes appearing in <100ms latency. The system must handle:
- Concurrent edits to the same paragraph/block
- Network interruptions and offline editing
- Conflict resolution without data loss
- Presence indicators (cursors, selections, online status)
- Scalability to 500 concurrent users per workspace

### Requirements
| Requirement | Target |
|-------------|--------|
| Sync latency (local → remote) | <100ms p99 |
| Conflict resolution | Automatic, no data loss |
| Offline support | Queue locally, sync on reconnect |
| Max document size | 10MB |
| Concurrent editors per doc | 50 |
| Presence update frequency | 30fps cursors, 1Hz presence |

### Constraints
- Must work with Next.js 14 (App Router) + React 18
- Backend: Supabase (PostgreSQL + Realtime)
- Team has experience with Yjs but not Automerge
- Operational simplicity preferred (fewer moving parts)
- Cost-effective at scale

## Decision
We will use **Yjs with y-websocket provider** for real-time collaboration, with **Supabase Realtime** for presence and awareness.

### Architecture
```
┌─────────────┐     WebSocket      ┌─────────────┐
│  Client A   │◄──────────────────►│  Yjs Server │
│  (Yjs Doc)  │   (y-websocket)    │  (Hocuspocus│
└─────────────┘                     │   or        │
       ▲                            │  y-websocket│
       │                            └──────┬──────┘
       │                                   │
       │ HTTP (REST)                       │ Postgres Changes
       ▼                                   ▼
┌─────────────┐                     ┌─────────────┐
│  Next.js    │                     │  Supabase   │
│  API Routes │                     │  PostgreSQL │
│  (Auth,     │                     │  (Source of │
│   Perms)    │                     │   Truth)    │
└─────────────┘                     └─────────────┘
       ▲                                   ▲
       │                                   │
       │           WebSocket               │
       └───────────────────────────────────┘
                    ▲
                    │
            ┌───────┴───────┐
            │  Supabase     │
            │  Realtime     │
            │  (Presence,   │
            │   Awareness)  │
            └───────────────┘
```

### Technology Choices

| Component | Choice | Rationale |
|-----------|--------|-----------|
| CRDT Library | **Yjs** | Mature, battle-tested (Figma, Notion-like apps), excellent TypeScript support, rich ecosystem (bindings for ProseMirror, Monaco, Quill) |
| Network Provider | **y-websocket** (Hocuspocus) | Simple WebSocket server, supports auth, persistence, awareness. Hocuspocus adds monitoring, tokens, extensions. |
| Presence/Awareness | **Supabase Realtime** | Already in stack, row-level subscriptions with RLS, scales automatically, integrates with auth |
| Persistence | **PostgreSQL (Supabase)** | y-websocket persists to Postgres; Supabase is source of truth for document content |
| Editor Binding | **ProseMirror + y-prosemirror** | Best-in-class rich text, schema-driven, collaborative editing proven |

### Data Flow

1. **Document Load**: Client fetches document Yjs state from `/api/documents/:id/state` (binary Yjs snapshot)
2. **Connect**: Client opens WebSocket to Hocuspocus with JWT auth
3. **Sync**: Yjs syncs client state with server (initial + incremental updates)
4. **Edit**: Local changes → Yjs → WebSocket → Server → Other clients
5. **Persist**: Hocuspocus periodically saves Yjs state to Postgres (debounced 2s)
6. **Presence**: Cursor/selection → Supabase Realtime broadcast → Other clients
7. **Offline**: Local Yjs doc queues changes; on reconnect, sync resolves conflicts

### Conflict Resolution
- Yjs uses CRDT (Conflict-free Replicated Data Type) — mathematically guarantees convergence
- No central authority needed; all peers equal
- Concurrent edits to same text: character-level merging preserves both users' intent
- Deletion + insertion at same position: both applied (insert wins for visibility)

## Alternatives Considered

### 1. Automerge + Custom WebSocket
| Pros | Cons |
|------|------|
| JSON-like document model | Less mature ecosystem |
| Good for non-text data | Fewer editor bindings |
| | Team has no experience |
| | Larger bundle size |

### 2. Firebase Realtime Database
| Pros | Cons |
|------|------|
| Managed, scales automatically | Vendor lock-in |
| Built-in presence | No PostgreSQL (our source of truth) |
| Offline sync built-in | Cost at scale |
| | Limited query capabilities |

### 3. Supabase Realtime Only (Postgres Changes)
| Pros | Cons |
|------|------|
| Single platform | Not designed for high-frequency collaborative editing |
| RLS integrated | No CRDT — last-write-wins or custom conflict resolution |
| | Would need custom OT/CRDT on top |

### 4. Custom Operational Transform (OT)
| Pros | Cons |
|------|------|
| Full control | Extremely complex to get right |
| | Months of development |
| | High bug risk (Google Docs took years) |

### 5. Liveblocks / PartyKit / Ably (Managed Collaboration)
| Pros | Cons |
|------|------|
| Zero infrastructure | Cost: $499+/mo at our scale |
| Built-in presence, comments | Another vendor dependency |
| | Less control over data |

## Consequences

### Positive
- **Proven technology**: Yjs powers Figma, Notion, many others
- **TypeScript first**: Excellent types, catches bugs at compile time
- **Offline-first**: Local-first architecture, graceful degradation
- **Editor flexibility**: Works with ProseMirror, Monaco, CodeMirror, Quill
- **Cost-effective**: Hocuspocus on 2x Railway/Render containers ~$50/mo
- **Supabase integration**: Presence uses existing auth + RLS

### Negative
- **Additional infrastructure**: Hocuspocus WebSocket server to operate
- **Binary state**: Yjs snapshots are binary (not human-readable in DB)
- **Learning curve**: CRDT concepts (awareness, providers, bindings)
- **Debugging**: Harder to inspect than JSON (use y-devtools)

### Risks & Mitigations
| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Hocuspocus scaling limits | Low | High | Horizontal scaling with Redis adapter; load test 10x |
| Yjs memory growth on large docs | Medium | Medium | Document size limit (10MB); garbage collection config |
| WebSocket connection storms | Low | High | Connection limits per IP/user; exponential backoff |
| Supabase Realtime quota | Low | Medium | Monitor usage; upgrade plan if needed |

## Implementation Plan

### Phase 1: Core Sync (Week 1-2)
- [ ] Set up Hocuspocus server (Docker, Railway)
- [ ] Implement Yjs + y-websocket client
- [ ] Document load/save API endpoints
- [ ] Basic ProseMirror + y-prosemirror integration

### Phase 2: Presence & Awareness (Week 3)
- [ ] Supabase Realtime presence channel
- [ ] Cursor/selection rendering
- [ ] Online/offline indicators
- [ ] User avatars in toolbar

### Phase 3: Persistence & Reliability (Week 4)
- [ ] Periodic snapshot persistence to Postgres
- [ ] Offline queue + reconnect sync
- [ ] Conflict resolution testing (chaos testing)
- [ ] Performance optimization

### Phase 4: Production Hardening (Week 5)
- [ ] Load testing (500 concurrent/doc)
- [ ] Monitoring (connection count, sync latency, errors)
- [ ] Runbooks for sync issues
- [ ] Documentation

## Monitoring & Observability

| Metric | Target | Alert Threshold |
|--------|--------|-----------------|
| Sync latency (p99) | <100ms | >500ms |
| Active WebSocket connections | <10,000 | >8,000 |
| Document save failures | 0 | >0 |
| Conflict resolution errors | 0 | >0 |
| Offline queue size | <100 ops | >1,000 ops |

## References
- [Yjs Documentation](https://docs.yjs.dev/)
- [Hocuspocus Documentation](https://hocuspocus.dev/)
- [Supabase Realtime](https://supabase.com/docs/guides/realtime)
- [ProseMirror Collaboration](https://prosemirror.net/docs/guide/#collaboration)
- [CRDT Research Paper](https://arxiv.org/abs/1805.04263)
- [Figma's Multiplayer Architecture](https://www.figma.com/blog/how-figmas-multiplayer-technology-works/)

## Changelog
- 2024-01-15: Initial version (Sarah Chen, Alex Rivera)
- 2024-02-01: Added Hocuspocus scaling details (Alex Rivera)
- 2024-02-15: Added offline support section (Priya Sharma)

---

*Template from: `references/templates.md` — ADR Template*
*Related: PRD (sample-prd.md), Threat Model (sample-threat-model.md)*