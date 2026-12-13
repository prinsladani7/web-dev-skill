# UX and Design System Standards

## Core Design Principles

- **Clarity**: Every screen has a clear purpose, readable hierarchy, understandable labels, and a primary next action.
- **Consistency**: Use shared tokens and components for spacing, type, color, radii, elevation, borders, icons, and interaction states.
- **Progressive Disclosure**: Expose common tasks first; reveal advanced controls when the user needs them.
- **Feedback**: Acknowledge actions immediately; show progress for slow work; distinguish success, warning, failure, and pending states.
- **Forgiveness**: Preserve drafts, support undo where safe, confirm destructive operations, and make recovery paths visible.
- **Accessibility**: Semantic HTML first; keyboard support; visible focus; labels; sufficient contrast; reduced motion; screen-reader status announcements.
- **Responsive Behavior**: Design content reflow rather than only shrinking a desktop canvas. Test real touch targets and narrow widths.
- **Content Design**: Plain language, specific action labels, concise help, honest pricing, meaningful empty states, and no deceptive consent patterns.

## Design System Setup Checklist

1. Define design direction and product personality using references, moodboard, and constraints; do not copy another company's exact branding or protected assets.
2. Define color roles: brand, text, surface, border, success, warning, danger, info, focus, and disabled — include light and dark themes if needed.
3. Define typography scale, line heights, weights, measure, hierarchy, and multilingual fallbacks.
4. Define a spacing scale, grid, max content widths, responsive breakpoints, radii, shadows, elevation, and z-index layers.
5. Create components with states: default, hover, focus-visible, active, disabled, loading, selected, invalid, success, and read-only.
6. Create layout primitives for page shell, navigation, content sections, forms, tables, cards, dialogs, banners, toasts, and empty states.
7. Document interaction behavior and keyboard operation for dialogs, menus, comboboxes, tabs, tables, date pickers, and command palettes.
8. Create content rules for headings, labels, error text, help text, dates, currencies, numbers, and confirmation language.
9. Add accessibility annotations and test rules to the component inventory.
10. Keep tokens centralized and versioned; do not scatter hard-coded colors and spacing values across unrelated components.

## Design Token & Component Inventory Template

```
Token groups: color, type, spacing, grid, radius, shadow, motion, z-index, breakpoints
Theme variants: light / dark / high contrast if required
Component | purpose | variants | states | keyboard | ARIA | responsive behavior | tests
Page template | content model | SEO metadata | analytics | owner
```

## 20 SaaS Interaction Patterns

| Pattern | Professional Implementation Rule | Acceptance Check |
|---------|----------------------------------|------------------|
| 1. Optimistic UI updates | Apply immediately only when outcome is predictable; reconcile with server and roll back on failure. | Failure visibly restores correct state; no false success remains |
| 2. Skeleton loaders | Use when layout shape is known and wait is meaningful; preserve dimensions to reduce layout shift. | Skeleton resembles content structure; announced appropriately; does not flicker for instant results |
| 3. Command palette | Provide discoverable keyboard shortcut, search, grouped actions, permissions, and focus management. | Can be opened, navigated, selected and dismissed by keyboard |
| 4. Persistent sidebar | Use for multi-area products; support collapse, active route, mobile drawer and current context. | State is understandable; does not trap focus or hide content |
| 5. Loading and empty states | Explain what is happening, why data is absent, and what the user can do next. | Empty state distinguishes no data, no results, no permission and failed fetch |
| 6. Autosave | Show saving/saved/error; debounce writes; handle conflicts and offline drafts. | No silent data loss; stale edits are detected |
| 7. Debouncing | Wait for a pause in rapid input, e.g. search suggestions. | Requests are reduced; final intended value always processed |
| 8. Throttling | Limit repeated events at a fixed rate, e.g. scroll/resize analytics. | UI remains responsive; important events are not dropped |
| 9. Smart form validation | Validate relevant fields at the right time; focus first error and preserve entries. | Errors are specific, accessible, and server rules still apply |
| 10. Bulk list actions | Support selection count, clear selection, preview scope and safe confirmation. | Mixed permissions and partial failures are reported clearly |
| 11. Reusable data table | Support sort, pagination, column sizing/visibility, row selection and responsive alternatives. | State persists predictably; semantic headers and labels exist |
| 12. Advanced filtering | Show active filters, reset, chips, saved views where useful, and transparent result counts. | Filters combine predictably and are keyboard accessible |
| 13. Keyboard shortcuts | Use consistent shortcuts; avoid overriding OS/browser and assistive-technology commands. | Shortcuts are discoverable, remappable where needed, and do not duplicate actions |
| 14. Tier-based indicators | Clearly show plan limits, usage and upgrade implications without dark patterns. | Limits are accurate; costs and downgrade effects are disclosed |
| 15. Onboarding data capture | Ask for only information needed now; allow skip and progressive completion. | Users can understand why each field is needed and change it later |
| 16. Referral/affiliate pages | Disclose incentives and terms; avoid fake scarcity or misleading claims. | Attribution, eligibility and reward logic are testable and transparent |
| 17. Custom 404 page | Explain that the resource is missing and offer search, home or relevant alternatives. | Unknown path returns correct HTTP 404, not a soft 200 |
| 18. Mobile SaaS layout | Prioritize tasks, collapse low-value panels, use touch-appropriate controls. | No horizontal overflow for primary journeys; no hover-only actions |
| 19. Destructive-action protection | Use confirmation for irreversible/high-impact actions; include scope and recovery/undo where possible. | Correct item and consequences named; authorization checked server-side |
| 20. Graceful error recovery | Preserve work, provide retry or alternative, and show correlation/help details when appropriate. | Retry is safe; duplicate side effects prevented; error state can recover |

## 20 Loader & Motion Families

Use selectively: choose one loading language per product.
- spinner arc, bouncing dots, pulse rings, indeterminate bar, skeleton shimmer, orbit, equalizer bars, square morph, liquid fill, dot grid wave, infinity trail, flipping square, gradient ring, typing dots, spoke spinner, percent bar, chasing squares, text shimmer, battery charge, bouncing ball

**Rules**:
- Use a progress bar only when progress can be measured; otherwise use indeterminate feedback.
- Use skeletons for known content shapes.
- Typing dots are appropriate for conversational generation, not generic page loads.
- Battery charge belongs to battery/energy contexts.
- Respect `prefers-reduced-motion` and never use animation as the only signal of status.

## UI State Matrix (Required for Every Important Interaction)

| State | What to Show | What to Avoid |
|-------|--------------|---------------|
| Initial | Meaningful default, clear primary action, sensible defaults | Blank screens or unexplained controls |
| Loading | Progress, skeleton, spinner or pending label depending on task | Infinite spinner without explanation |
| Success | Confirmation and next useful action | Toast that disappears before critical detail is read |
| Empty | Why there is no data; create/import/search action | Treating all empty states as failures |
| No results | Show filters/search terms and reset option | Confusing no match with no stored data |
| Validation | Field-specific error, summary for long forms, preserve input | Vague red text or clearing the form |
| Permission denied | Safe explanation and route to request access where appropriate | Leaking whether another user's private record exists |
| Network/dependency failure | Retry where safe, preserve draft, alternative route | Retrying a payment or booking blindly |
| Offline | State what is available and what is queued | Pretending a server save completed |
| Destructive action | Scope, consequence, confirmation and recovery option if possible | Dark patterns or preselected irreversible consent |

## Professional Product References (Learn the Pattern, Do Not Clone the Brand)

| Reference | Useful Design Lesson | Do Not Copy |
|-----------|---------------------|-------------|
| Stripe | Clear product storytelling, trust cues, concise technical documentation, staged complexity | Brand identity, exact layouts, copy, illustrations, code/assets |
| Linear | Dense but orderly SaaS workspace, command-driven navigation, fast feedback | Exact interaction styling, icons, proprietary visual system |
| GitHub | Searchable developer documentation, clear repository objects, activity history | Brand system, copied code/content, confusingly similar product identity |
| Airbnb | Search-led discovery, filtering, listing detail, trust and booking confidence | Listing content, photography, interface assets, protected marks |
| GOV.UK | Task-first information architecture, plain language, restrained visual style | Government identity or implied endorsement |
| Notion | Progressive disclosure, flexible content blocks, contextual editing | Proprietary editor design or asset library |
| Shopify Admin | Operational dashboards, clear order/product workflows and statuses | Exact brand, components, iconography or UI copy |