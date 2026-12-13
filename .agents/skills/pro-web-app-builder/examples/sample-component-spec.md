# Component Specification: Collaborative Document Editor

## Overview
- **Component Name**: `CollaborativeEditor`
- **Package**: `@teamworkspace/editor`
- **Version**: 1.0.0
- **Owner**: Frontend Platform Team
- **Date**: 2024-01-15
- **Status**: Approved for Implementation
- **Related**: PRD (sample-prd.md), ADR-012 (Real-time Collaboration), Design System v3.2

---

## 1. Purpose & Scope

### 1.1 Description
A rich-text collaborative editing component built on ProseMirror + Yjs, providing real-time multi-user editing with presence indicators (cursors, selections), @mentions, slash commands, and inline comments.

### 1.2 Use Cases
| Use Case | Priority | Description |
|----------|----------|-------------|
| UC-01: Real-time co-authoring | P0 | Multiple users edit simultaneously with <100ms sync latency |
| UC-02: Presence awareness | P0 | See other users' cursors, selections, online status |
| UC-03: @mentions | P1 | Type `@` to mention workspace members, triggers notification |
| UC-04: Slash commands | P1 | Type `/` for block types (heading, list, code, table, etc.) |
| UC-05: Inline comments | P1 | Highlight text → add comment thread |
| UC-06: Offline editing | P2 | Queue changes locally, sync on reconnect |
| UC-07: Version history | P2 | Browse/restore previous document versions |

### 1.3 Out of Scope
- Video/audio calls (integrate separately)
- AI writing assistant (v1.1)
- Advanced table editing (basic tables only)
- Mathematical formulas (LaTeX)
- Diagram/whiteboard embedding

---

## 2. Design & UX

### 2.1 Design Files
- [Figma: Collaborative Editor](https://figma.com/file/editor-component)
- [Prototype: Editor Interactions](https://figma.com/proto/editor-interactions)
- [Component States](https://figma.com/file/editor-states)

### 2.2 Visual Specification

#### Toolbar
```
┌─────────────────────────────────────────────────────────────────────┐
│  [← Undo] [→ Redo]  |  [H1] [H2] [H3]  |  [B] [I] [U] [S] [Code]  │
│  [• List] [1. List] [✓ Task] ["] Quote  [{} Code] [⋮ More]        │
│  [@ Mention] [# Link] [🖼 Image] [📎 File] [💬 Comment] [👥 Share]  │
└─────────────────────────────────────────────────────────────────────┘
```

#### Editor Canvas
- Min-height: 400px (expands with content)
- Max-width: 880px (prose width)
- Line height: 1.6
- Font: Inter, system-ui, 16px base

#### Presence Indicators
- **Remote cursors**: 2px vertical line + user color + name label (fade after 2s idle)
- **Remote selections**: Semi-transparent highlight in user color
- **Avatar stack**: Top-right, max 5 avatars + "+N" overflow
- **Online indicator**: Green dot on avatar (heartbeat <30s)

#### States
| State | Visual | Behavior |
|-------|--------|----------|
| Empty | Placeholder text "Start writing…" | Shows on mount, hides on focus |
| Editing | Normal | Cursor blinking, toolbar active |
| Collaborating | Presence indicators visible | Real-time sync active |
| Saving | "Saving…" badge + spinner | Debounced 2s, shows on change |
| Saved | "Saved" badge (2s) | Green checkmark |
| Sync Error | "Sync failed — retrying" + warning icon | Auto-retry with backoff |
| Offline | "Offline — changes queued" + cloud-off icon | Local-only mode |
| Read-only | Muted toolbar, no cursor | Viewer role or locked doc |

### 2.3 Responsive Behavior
| Breakpoint | Toolbar | Canvas | Presence |
|------------|---------|--------|----------|
| Desktop (≥1024px) | Full horizontal | 880px centered | Full avatar stack |
| Tablet (768-1023px) | Full horizontal | 100% - 32px | Full avatar stack |
| Mobile (<768px) | Collapsible (sheet) | 100% - 16px | Avatar popover |

### 2.4 Accessibility
- **Keyboard**: All toolbar actions reachable via `Tab`/`Shift+Tab`, `Enter`/`Space` to activate
- **Shortcuts**: `Cmd+B` bold, `Cmd+I` italic, `Cmd+K` link, `Cmd+Shift+M` mention, `Cmd+/` commands
- **Screen Reader**: ARIA live region for presence announcements ("Sarah joined", "Alex left")
- **Focus**: Visible outline (2px, brand color), focus trap in modals/sheets
- **Reduced Motion**: Disable cursor animations, smooth scroll
- **High Contrast**: Toolbar icons use currentColor, borders 2px minimum
- **Zoom 200%**: No horizontal scroll, toolbar wraps to 2 rows

---

## 3. Technical Architecture

### 3.1 Dependencies
| Package | Version | Purpose |
|---------|---------|---------|
| `prosemirror-state` | ^1.4 | Core editor state |
| `prosemirror-view` | ^1.33 | Editor view |
| `prosemirror-model` | ^1.22 | Document schema |
| `prosemirror-schema-basic` | ^1.2 | Basic nodes/marks |
| `prosemirror-schema-list` | ^1.4 | List nodes |
| `prosemirror-keymap` | ^1.2 | Keyboard bindings |
| `prosemirror-history` | ^1.4 | Undo/redo |
| `prosemirror-collab` | ^1.3 | Collaborative editing |
| `yjs` | ^13.6 | CRDT library |
| `y-prosemirror` | ^1.2 | Yjs ↔ ProseMirror binding |
| `y-websocket` | ^1.5 | WebSocket provider |
| `@supabase/supabase-js` | ^2.39 | Realtime presence |
| `zustand` | ^4.5 | Local UI state |
| `@tanstack/react-query` | ^5.17 | Server state |

### 3.2 Component Structure
```
CollaborativeEditor/
├── index.tsx                    # Main export
├── CollaborativeEditor.tsx      # Container component
├── EditorCore.tsx               # ProseMirror setup
├── Toolbar/
│   ├── Toolbar.tsx              # Main toolbar
│   ├── ToolbarGroup.tsx         # Grouped buttons
│   ├── FormattingButtons.tsx    # B, I, U, Code, Strikethrough
│   ├── BlockTypeSelect.tsx      # H1, H2, H3, Quote, Code, List
│   ├── InsertMenu.tsx           # Image, File, Table, HR, Comment
│   ├── MentionTrigger.tsx       # @mention autocomplete
│   ├── SlashCommandMenu.tsx     # /command palette
│   └── ShareButton.tsx          # Share dialog trigger
├── Presence/
│   ├── PresenceProvider.tsx     # Supabase Realtime subscription
│   ├── RemoteCursors.tsx        # Yjs awareness → cursor overlay
│   ├── RemoteSelections.tsx     # Yjs awareness → selection highlight
│   ├── AvatarStack.tsx          # Top-right user avatars
│   └── UserColor.ts             # Consistent color assignment
├── Comments/
│   ├── CommentThread.tsx        # Inline comment marker + thread
│   ├── CommentForm.tsx          # Add/edit comment
│   └── CommentResolver.tsx      # Resolve/unresolve
├── Status/
│   ├── SyncStatus.tsx           # Saving/Saved/Error/Offline
│   └── ConnectionIndicator.tsx  # WebSocket status
├── schema/
│   ├── nodes.ts                 # Custom nodes (taskList, mention, etc.)
│   ├── marks.ts                 # Custom marks (comment, link)
│   └── schema.ts                # ProseMirror Schema composition
├── hooks/
│   ├── useYjsDoc.ts             # Yjs document lifecycle
│   ├── usePresence.ts           # Presence subscription
│   ├── useComments.ts           # Comment CRUD
│   └── useSyncStatus.ts         # Sync state machine
├── utils/
│   ├── yjsHelpers.ts            # Snapshot, diff, export
│   ├── prosemirrorHelpers.ts    # Serialization, commands
│   └── colorUtils.ts            # User color generation
├── types.ts                     # TypeScript interfaces
├── constants.ts                 # Config, defaults
└── CollaborativeEditor.stories.tsx  # Storybook stories
```

### 3.3 Data Flow
```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Server    │     │  Yjs Doc    │     │  ProseMirror│
│  (Hocuspocus)│◄───►│  (CRDT)     │◄───►│   View      │
└──────┬──────┘     └──────┬──────┘     └──────┬──────┘
       │                   │                   │
       │ WebSocket         │                   │
       │ (y-websocket)     │                   │
       ▼                   ▼                   ▼
┌─────────────────────────────────────────────────────────┐
│                    React Component                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Toolbar    │  │  Presence    │  │  Comments    │  │
│  │  (commands)  │  │  (cursors,   │  │  (threads,   │  │
│  │              │  │   selections)│  │   markers)   │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
       │                   │                   │
       ▼                   ▼                   ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  Supabase   │     │  Supabase   │     │   REST API  │
│  Realtime   │     │  Realtime   │     │  (comments, │
│  (presence) │     │  (awareness)│     │   mentions) │
└─────────────┘     └─────────────┘     └─────────────┘
```

---

## 4. Props & Configuration

### 4.1 Component Props
```typescript
interface CollaborativeEditorProps {
  // Required
  documentId: string;                    // UUID
  workspaceId: string;                   // UUID
  initialContent?: string;               // ProseMirror JSON or HTML
  initialVersion?: number;               // For optimistic locking

  // Callbacks
  onSave?: (content: string, version: number) => Promise<void>;
  onContentChange?: (content: string) => void;
  onPresenceChange?: (users: PresenceUser[]) => void;
  onError?: (error: EditorError) => void;

  // Permissions
  canEdit?: boolean;                     // Default: true
  canComment?: boolean;                  // Default: true
  canShare?: boolean;                    // Default: true

  // Features
  enableMentions?: boolean;              // Default: true
  enableSlashCommands?: boolean;         // Default: true
  enableComments?: boolean;              // Default: true
  enablePresence?: boolean;              // Default: true
  enableOffline?: boolean;               // Default: true

  // Customization
  placeholder?: string;                  // Default: "Start writing…"
  maxContentLength?: number;             // Default: 500000 chars
  autoSaveInterval?: number;             // Default: 2000ms
  mentionUsers?: MentionUser[];          // Preload mention suggestions

  // Styling
  className?: string;
  style?: React.CSSProperties;
  toolbarPosition?: 'top' | 'bottom' | 'floating';  // Default: 'top'

  // Ref
  ref?: React.Ref<EditorHandle>;
}
```

### 4.2 Editor Handle (Imperative API)
```typescript
interface EditorHandle {
  // Content
  getContent(): string;                  // ProseMirror JSON
  getHTML(): string;                     // Serialized HTML
  getText(): string;                     // Plain text
  setContent(content: string): void;     // Replace entire document
  insertContent(content: string): void;  // Insert at cursor

  // History
  undo(): void;
  redo(): void;
  canUndo(): boolean;
  canRedo(): boolean;

  // Selection
  getSelection(): { from: number; to: number } | null;
  setSelection(from: number, to: number): void;
  focus(): void;
  blur(): void;

  // Sync
  save(): Promise<void>;                 // Force save
  sync(): Promise<void>;                 // Force sync with server

  // Presence
  getConnectedUsers(): PresenceUser[];
  setPresenceData(data: PresenceData): void;

  // Comments
  addComment(threadId: string, selection: { from: number; to: number }): void;
  getComments(): CommentThread[];
}
```

---

## 5. State Management

### 5.1 Yjs Document Lifecycle
```typescript
// useYjsDoc.ts
const ydoc = useMemo(() => new Y.Doc(), []);
const provider = useMemo(() => new WebsocketProvider(
  'wss://hocuspocus.teamworkspace.app',
  documentId,
  ydoc,
  { auth: accessToken }
), [documentId, accessToken]);

// Awareness for presence
const awareness = provider.awareness;
awareness.setLocalStateField('user', { id, name, color, avatar });

// Persistence
ydoc.on('update', debounce((update) => {
  saveToServer(update);
}, 2000));

// Cleanup
useEffect(() => () => {
  provider.disconnect();
  ydoc.destroy();
}, []);
```

### 5.2 Sync Status State Machine
```
         ┌──────────────┐
         │  CONNECTING  │
         └──────┬───────┘
                │ connected
                ▼
         ┌──────────────┐     ┌──────────────┐
    ┌──►│   SYNCED     │────►│   SAVING     │
    │   └──────────────┘     └──────┬───────┘
    │        │ saved               │
    │        │                     ▼
    │        │              ┌──────────────┐
    │        └──────────────►│    SAVED     │
    │                        └──────┬───────┘
    │                               │ 2s
    │                               ▼
    │                        ┌──────────────┐
    └────────────────────────│   SYNCED     │
                             └──────────────┘

Error transitions (from any state):
  SYNCED/SAVING/SAVED ──error──► SYNC_ERROR ──retry──► CONNECTING
  CONNECTING ──offline──► OFFLINE ──online──► CONNECTING
```

---

## 6. Events & Callbacks

### 6.1 Editor Events
| Event | Payload | Description |
|-------|---------|-------------|
| `contentChange` | `{ content: string, version: number }` | Fired on each transaction (debounced 150ms) |
| `selectionChange` | `{ from: number, to: number, empty: boolean }` | Cursor/selection moved |
| `save` | `{ content: string, version: number }` | Auto-save or manual save triggered |
| `syncStatusChange` | `{ status: SyncStatus, error?: Error }` | Sync state transition |
| `presenceChange` | `{ users: PresenceUser[] }` | Remote users joined/left/updated |
| `commentAdded` | `{ threadId: string, comment: Comment }` | New comment on document |
| `commentResolved` | `{ threadId: string, resolved: boolean }` | Thread resolved/unresolved |
| `mentionSelected` | `{ user: MentionUser, triggerPosition: number }` | @mention inserted |
| `slashCommandExecuted` | `{ command: string, params: object }` | /command executed |
| `error` | `{ code: string, message: string, recoverable: boolean }` | Editor error |

---

## 7. API Integration

### 7.1 Document Load
```typescript
// GET /api/v1/workspaces/:workspaceId/documents/:documentId/state
// Response: { state: base64YjsState, version: number }
const response = await fetch(`/api/v1/workspaces/${workspaceId}/documents/${documentId}/state`);
const { state, version } = await response.json();
Y.applyUpdate(ydoc, Uint8Array.from(atob(state), c => c.charCodeAt(0)));
```

### 7.2 Document Save
```typescript
// POST /api/v1/workspaces/:workspaceId/documents/:documentId/state
// Body: { state: base64YjsState, version: number }
const update = Y.encodeStateAsUpdate(ydoc);
await fetch(`/api/v1/workspaces/${workspaceId}/documents/${documentId}/state`, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json', 'Idempotency-Key': uuid() },
  body: JSON.stringify({ state: btoa(String.fromCharCode(...update)), version })
});
```

### 7.3 Mentions Search
```typescript
// GET /api/v1/workspaces/:workspaceId/members?query=:query
// Response: { data: MentionUser[] }
```

### 7.4 Comments
```typescript
// POST /api/v1/workspaces/:workspaceId/comments
// Body: { content, document_id, selection, block_id }

// PATCH /api/v1/workspaces/:workspaceId/comments/:commentId
// Body: { content } or { resolved: true }

// GET /api/v1/workspaces/:workspaceId/comments?document_id=:id
```

---

## 8. Testing Requirements

### 8.1 Unit Tests (Vitest + React Testing Library)
| Test | Coverage Target |
|------|-----------------|
| Toolbar button actions (bold, italic, headings) | 100% |
| Slash command menu open/close/execute | 100% |
| Mention trigger filter/selection | 100% |
| Sync status state machine transitions | 100% |
| Presence user color assignment consistency | 100% |
| Comment thread add/edit/resolve/delete | 100% |
| Content serialization (JSON, HTML, text) | 100% |
| Keyboard shortcuts | 90% |

### 8.2 Integration Tests (Playwright)
| Scenario | Priority |
|----------|----------|
| Two users edit same paragraph simultaneously | P0 |
| User joins → sees existing cursors/selections | P0 |
| Network disconnect → offline indicator → reconnect sync | P0 |
| @mention triggers notification | P1 |
| Inline comment thread creation and resolution | P1 |
| Large document (10k chars) load performance | P1 |
| Mobile toolbar sheet open/close | P1 |
| Reduced motion preference respected | P2 |

### 8.3 Visual Regression (Chromatic)
- All toolbar states (default, hover, active, disabled)
- Presence indicators (1-5 users, overflow)
- Comment markers (active, resolved, hover)
- Sync status badges (saving, saved, error, offline)
- Empty, editing, read-only states
- Light/dark mode, high contrast

### 8.4 Accessibility Tests
- axe-core: 0 violations (CI)
- Keyboard navigation: All toolbar actions reachable
- Screen reader: NVDA + VoiceOver announce presence changes
- Focus management: Modals trap focus, escape closes
- Color contrast: All text 4.5:1, UI 3:1

### 8.5 Performance Benchmarks
| Metric | Target |
|--------|--------|
| Initial render (10k char doc) | <200ms |
| Keystroke latency (local) | <16ms |
| Sync latency (local→remote) | <100ms p99 |
| Memory growth (1hr session) | <50MB |
| Bundle size (gzipped) | <150KB |

---

## 9. Error Handling

### 9.1 Error Codes
| Code | HTTP | User Message | Recovery |
|------|------|--------------|----------|
| `EDITOR_LOAD_FAILED` | 500 | "Couldn't load document. Retrying…" | Auto-retry 3x |
| `EDITOR_SAVE_FAILED` | 500 | "Save failed. Your changes are safe locally." | Queue + retry |
| `SYNC_CONFLICT` | 409 | "Document was modified elsewhere. Merging…" | Auto-merge (Yjs) |
| `VERSION_MISMATCH` | 409 | "Document version conflict. Reloading…" | Force reload |
| `PERMISSION_DENIED` | 403 | "You don't have permission to edit." | Read-only mode |
| `DOCUMENT_TOO_LARGE` | 413 | "Document exceeds size limit." | Block input |
| `WEBSOCKET_DISCONNECTED` | - | "Connection lost. Working offline…" | Offline mode |
| `PRESENCE_FAILED` | - | "Couldn't load collaborators." | Retry silently |

### 9.2 Error Boundaries
- `EditorErrorBoundary`: Catches render errors, shows fallback with "Try reloading"
- `SyncErrorBoundary`: Catches sync errors, shows banner with retry button
- `PresenceErrorBoundary`: Non-blocking, logs to Sentry, degrades gracefully

---

## 10. Security Considerations

| Concern | Mitigation |
|---------|------------|
| XSS in content | ProseMirror schema validates nodes/marks; DOMPurify on HTML output |
| XSS in mentions | User names escaped in mention nodes; no raw HTML |
| Content injection | Schema restricts allowed marks/nodes; no `dangerouslySetInnerHTML` |
| DoS via large docs | Max 10MB / 500k chars; client + server enforcement |
| Presence spoofing | Awareness state signed via JWT; server validates |
| Comment injection | Content sanitized; max 10k chars; rate limited |

---

## 11. Performance Optimizations

| Optimization | Implementation |
|--------------|----------------|
| Virtual scrolling | For long documents (>5k lines), render viewport + buffer |
| Debounced sync | 2s debounce, batch updates |
| Lazy toolbar | Load heavy menus (slash, mention) on demand |
| Memoized components | `React.memo` on Toolbar groups, Presence overlays |
| Yjs awareness throttling | Cursor position sent at 30fps max |
| Code splitting | Editor core + toolbar separate chunks |
| Web Workers | Yjs encoding/decoding off main thread (v1.1) |

---

## 12. Rollout Plan

| Phase | Scope | Target |
|-------|-------|--------|
| Alpha | Internal dogfood (docs < 5k chars) | 2024-02-01 |
| Beta | 10 external workspaces, all features | 2024-03-01 |
| GA | All workspaces, feature flag 100% | 2024-04-15 |

### Feature Flags
- `ff_collaborative_editor` — Main toggle
- `ff_editor_mentions` — @mentions
- `ff_editor_comments` — Inline comments
- `ff_editor_offline` — Offline queue
- `ff_kill_editor` — Emergency kill switch

---

## 13. Migration & Compatibility

### 13.1 From Legacy Editor (v0.x)
- Legacy used Quill + custom OT — not compatible
- Migration: Export HTML → import via ProseMirror HTML parser
- One-time migration script in `scripts/migrate-editor.ts`

### 13.2 Schema Versioning
- ProseMirror schema version in document metadata
- Migration functions for schema upgrades
- Backward compatible: unknown nodes render as fallback

---

## 14. Monitoring & Observability

### 14.1 Metrics
| Metric | Type | Target | Alert |
|--------|------|--------|-------|
| `editor_load_duration_ms` | Histogram | p99 < 2000 | >5000 |
| `editor_sync_latency_ms` | Histogram | p99 < 100 | >500 |
| `editor_save_failure_rate` | Counter | < 0.1% | >1% |
| `editor_active_sessions` | Gauge | - | - |
| `editor_offline_sessions` | Gauge | < 5% | >20% |

### 14.2 Traces
- `editor.load` — Document load + Yjs init
- `editor.sync` — WebSocket sync cycle
- `editor.save` — Persist to server
- `editor.presence` — Awareness updates

### 14.3 Logs
Structured JSON: `{ timestamp, level, component: 'CollaborativeEditor', documentId, workspaceId, userId, event, metadata }`

---

## 15. Documentation Links

- [Storybook](https://storybook.teamworkspace.app/?path=/story/editor-collaborativeeditor)
- [API Reference](https://docs.teamworkspace.app/components/editor)
- [Migration Guide](https://docs.teamworkspace.app/migration/editor-v1)
- [Accessibility Checklist](https://docs.teamworkspace.app/a11y/editor)

---

*Template from: `references/templates.md` — Component Specification Template*
*Related: PRD (sample-prd.md), ADR-012 (sample-adr.md), API Contract (sample-api-contract.yaml), Data Model (sample-data-model.md)*