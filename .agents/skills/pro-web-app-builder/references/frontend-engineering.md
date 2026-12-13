# Frontend Engineering Standards

## Architecture Selection Decision Matrix

| Situation | Default Choice | Escalate When |
|-----------|----------------|---------------|
| Landing page, portfolio, content site | Static generation / CMS + CDN | Personalized dynamic content or complex transactions required |
| Small SaaS or internal tool | Modular monolith with clear service/domain boundaries | Different modules need separate scaling, reliability or ownership |
| Transactional product | Relational DB, explicit transactions and constraints | Specialized search, analytics or event workloads need separate stores |
| Search-heavy content/catalog | Dedicated search index alongside source of truth | Search relevance, volume or latency demands specialist architecture |
| Async jobs | Managed queue + idempotent workers | Throughput, ordering, replay or event integration justify event streaming |
| Global high-traffic platform | CDN, regional strategy, managed services and measured scaling | Latency, data residency, availability or isolation requirements demand multi-region design |
| Microservices proposal | Do not adopt by default | Separate ownership, independent deployment, scaling, fault isolation and operational maturity justify the cost |

## Frontend Engineering Standards

- **Framework & Tooling**: Use a supported framework and current stable tooling. Verify framework maintenance, security advisories, browser support and migration path at project start; do not hardcode stale framework version recommendations into a long-lived skill.
- **TypeScript**: Use TypeScript or equivalent static typing where practical; enable strict compiler options and avoid unsafe casts that suppress known defects.
- **Rendering Strategy**: Choose SSR, SSG, ISR or client rendering according to content freshness, personalization, SEO and latency needs. Ensure core content and metadata are discoverable by crawlers when search visibility matters.
- **Semantic HTML**: Use semantic elements: links for navigation, buttons for actions, form controls for input, headings for structure, and landmarks for page regions.
- **Layout & Responsive**: Use CSS Grid/Flexbox and responsive tokens. Avoid fixed widths that overflow. Test narrow mobile, tablet, desktop, large text and zoom.
- **Image Optimization**: Optimize images with correct dimensions, responsive sources, modern formats, compression and lazy loading below the fold. Do not lazy-load the main LCP image without reason.
- **Performance**: Use route-based code splitting, remove dead dependencies, avoid unnecessary hydration, and budget JS payloads.
- **State Management**: Keep state ownership clear. Avoid duplicating derived state or using global state for data that belongs to a component or server cache.
- **Data Fetching**: Use stable keys and correct cache invalidation. Handle stale data, race conditions, cancellation and optimistic rollback.
- **Security**: Never treat hidden buttons, client route guards, feature flags, or client-side role checks as security controls.

## Component State Requirements

Every interactive component must handle these states:
- Default
- Hover
- Focus-visible
- Active
- Disabled
- Loading
- Selected
- Invalid
- Success
- Read-only

## Accessibility Requirements (Component Level)

- Keyboard: every action operable without a pointer; visible focus; logical tab order; no keyboard trap
- Screen reader: meaningful names, roles, values, labels, headings, landmarks, status announcements and error descriptions
- Visual: sufficient text/non-text contrast, zoom/reflow, no color-only communication, readable line length and text resizing
- Touch: target size/spacing appropriate to user context; alternatives to dragging; no hover-only content
- Motion: honor reduced motion; prevent flashing; provide pause/stop where required
- Forms: persistent labels, explicit required/optional state, grouped controls, accessible errors and review before high-impact submission