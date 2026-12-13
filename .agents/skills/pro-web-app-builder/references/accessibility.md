# Accessibility Standards (WCAG 2.2 AA Baseline)

## Conformance Target

**WCAG 2.2 Level AA** — All success criteria at Level A and AA must be met. Level AAA criteria are encouraged where feasible but not mandatory.

## Four Principles (POUR)

### Perceivable
- **1.1.1 Non-text Content** — All images, icons, charts have text alternatives. Decorative images use `alt=""` or CSS background.
- **1.2.1 Audio-only/Video-only** — Transcript for audio; audio description or transcript for video.
- **1.2.2 Captions (Prerecorded)** — Synchronized captions for all prerecorded audio in video.
- **1.2.3 Audio Description or Media Alternative** — Audio description or full text alternative for prerecorded video.
- **1.2.4 Captions (Live)** — Captions for live audio content.
- **1.2.5 Audio Description (Prerecorded)** — Audio description for prerecorded video.
- **1.3.1 Info and Relationships** — Structure conveyed via semantic HTML (headings, lists, tables, landmarks, labels).
- **1.3.2 Meaningful Sequence** — Reading order matches visual order in code.
- **1.3.3 Sensory Characteristics** — Instructions don't rely solely on shape, color, size, visual location, orientation, or sound.
- **1.3.4 Orientation** — Content works in both portrait and landscape unless essential.
- **1.3.5 Identify Input Purpose** — Autocomplete attributes on fields collecting personal info.
- **1.4.1 Use of Color** — Color not the only visual means of conveying information, indicating action, prompting response, or distinguishing elements.
- **1.4.2 Audio Control** — Auto-playing audio >3s has pause/stop or independent volume control.
- **1.4.3 Contrast (Minimum)** — Text 4.5:1; large text (18.5px bold / 24px) 3:1; UI components and graphics 3:1.
- **1.4.4 Resize Text** — Text resizable up to 200% without loss of content/function; no horizontal scrolling at 320px width.
- **1.4.5 Images of Text** — Use text instead of images of text unless essential (logo, brand).
- **1.4.10 Reflow** — Content works at 320px width (vertical) and 256px height (horizontal) without 2D scrolling.
- **1.4.11 Non-text Contrast** — UI components, graphical objects 3:1 against adjacent colors.
- **1.4.12 Text Spacing** — No loss of content/function when user sets: line height 1.5x, paragraph spacing 2x, letter spacing 0.12x, word spacing 0.16x.
- **1.4.13 Content on Hover/Focus** — Dismissible, hoverable, persistent additional content.

### Operable
- **2.1.1 Keyboard** — All functionality operable through keyboard without specific timing.
- **2.1.2 No Keyboard Trap** — Focus can move away from any component using keyboard only.
- **2.1.4 Character Key Shortcuts** — If shortcuts use only letter/number/punctuation: turn off, remap, or active only on focus.
- **2.2.1 Timing Adjustable** — Time limits: turn off, adjust (10x), extend (20s), or essential/real-time exception.
- **2.2.2 Pause, Stop, Hide** — Moving/blinking/scrolling >5s: pause/stop/hide; auto-updating: pause/stop/hide/frequency.
- **2.3.1 Three Flashes or Below** — No content flashes >3 times per second.
- **2.4.1 Bypass Blocks** — Skip to main content link/mechanism.
- **2.4.2 Page Titled** — Descriptive `<title>` identifying page purpose.
- **2.4.3 Focus Order** — Focus order preserves meaning and operability.
- **2.4.4 Link Purpose (In Context)** — Link purpose determinable from link text or context.
- **2.4.5 Multiple Ways** — Multiple ways to locate a page (nav, search, sitemap) except process steps.
- **2.4.6 Headings and Labels** — Headings and labels describe topic/purpose.
- **2.4.7 Focus Visible** — Visible focus indicator (2px min, 3:1 contrast against adjacent, not obscured).
- **2.4.11 Focus Not Obscured (Minimum)** — Focused element not fully hidden by author-created content.
- **2.4.12 Focus Not Obscured (Enhanced)** — Focused element not partially hidden by author-created content.
- **2.4.13 Focus Appearance** — Focus indicator: 2px thick, 3:1 contrast, not obscured, encloses element.
- **2.5.1 Pointer Gestures** — Multipoint/path-based gestures have single-pointer alternative unless essential.
- **2.5.2 Pointer Cancellation** — Down-event doesn't execute; up-event reverses; completion on up-event.
- **2.5.3 Label in Name** — Accessible name contains visible label text.
- **2.5.4 Motion Actuation** — Motion-triggered function has alternative; can be disabled.
- **2.5.5 Target Size (Minimum)** — Touch targets ≥ 24×24 CSS pixels (or 44×44 for AAA).
- **2.5.6 Concurrent Input Mechanisms** — Don't disable platform inputs (touch, keyboard, mouse, stylus).
- **2.5.7 Dragging Movements** — Dragging has single-pointer alternative unless essential.
- **2.5.8 Target Size (Minimum)** — Interactive targets ≥ 24×24 CSS pixels (AA), 44×44 (AAA).

### Understandable
- **3.1.1 Language of Page** — Default language in `html lang`.
- **3.1.2 Language of Parts** — Changes in language identified in code.
- **3.2.1 On Focus** — Focus doesn't initiate change of context.
- **3.2.2 On Input** — Changing input doesn't auto-submit/context-change unless warned.
- **3.2.3 Consistent Navigation** — Repeated navigation same relative order.
- **3.2.4 Consistent Identification** — Same function = same label/name/icon.
- **3.2.5 Change on Request** — Context changes only on user request.
- **3.3.1 Error Identification** — Errors identified and described in text.
- **3.3.2 Labels or Instructions** — Labels/instructions provided for user input.
- **3.3.3 Error Suggestion** — Suggestions for correction when known.
- **3.3.4 Error Prevention (Legal/Financial/Data)** — Reversible, checked, confirmed for high-stakes.
- **3.3.7 Redundant Entry** — Avoid re-entering same info; auto-populate or select.
- **3.3.8 Accessible Authentication (Minimum)** — No cognitive function test (memorize, transcribe, calculate, solve puzzle) for authentication unless alternative or assistance.
- **3.3.9 Accessible Authentication (Enhanced)** — No cognitive function test at all for authentication.

### Robust
- **4.1.1 Parsing** — Valid HTML; unique IDs; proper nesting (largely obsolete in 2.2 but still relevant).
- **4.1.2 Name, Role, Value** — UI components: accessible name, role, value, state programmatically determinable.
- **4.1.3 Status Messages** — Status messages announced via ARIA live regions without focus.

## Component-Level Requirements

### Buttons & Links
- `<button>` for actions, `<a href>` for navigation — never swap
- Accessible name from text content, `aria-label`, or `aria-labelledby`
- Visible focus state (2px outline, 3:1 contrast)
- Disabled state: `disabled` attribute (not `aria-disabled` alone), visually distinct

### Form Controls
- Every input has associated `<label>` (explicit `for`/`id` or wrapping)
- Required fields: `required` attribute + `aria-required="true"` + visual indicator
- Error messages: `aria-describedby` linking to error text; `aria-invalid="true"`
- Help text: `aria-describedby` linking to help text
- Autocomplete attributes for personal info fields
- Group related fields: `<fieldset>` + `<legend>`
- Select: native `<select>` preferred; custom combobox must implement full ARIA pattern

### Dialogs & Modals
- `role="dialog"` or `role="alertdialog"` with `aria-modal="true"`
- `aria-labelledby` referencing heading; `aria-describedby` for description
- Focus trapped within; initial focus on first focusable element or heading
- Escape closes; focus returns to trigger
- Background inert (`inert` attribute or ARIA `aria-hidden`)

### Navigation & Menus
- Landmarks: `<nav>`, `<main>`, `<aside>`, `<header>`, `<footer>`, `<section aria-label>`
- Skip link: `<a href="#main" class="skip-link">Skip to main content</a>` (visible on focus)
- Menu button: `aria-haspopup="true" aria-expanded="false"` + `aria-controls`
- Menu items: `role="menuitem"`; keyboard: Arrow keys, Home/End, Escape, Enter/Space

### Tables
- `<table>` with `<caption>` describing purpose
- `<thead>` with `<th scope="col">`; `<tbody>` with `<th scope="row">` for row headers
- Complex tables: `headers`/`id` associations
- Responsive: horizontal scroll container, not stacked layout that loses headers

### Images & Media
- Informative images: descriptive `alt` text conveying purpose
- Decorative: `alt=""` (empty, not missing)
- Complex charts/graphs: `alt` summary + accessible data table or long description
- SVG: `role="img" aria-labelledby="title desc"` with `<title>` and `<desc>`
- Video: `<track kind="captions">`, audio description track, transcript link
- Audio: transcript provided

### Live Regions
- `aria-live="polite"` for non-urgent updates (toasts, status)
- `aria-live="assertive"` for urgent (errors, warnings)
- `aria-atomic="true"` for full message; `aria-relevant` for additions/removals
- Status messages: `role="status"` or `role="alert"`

## Testing Requirements

### Automated (CI Gate)
- **axe-core** / **Lighthouse Accessibility** — Zero violations at AA level
- **eslint-plugin-jsx-a11y** — Lint-time checks
- **pa11y-ci** — Page-level regression testing

### Manual (Per Release)
- **Keyboard-only navigation** — Tab through every page; all interactive reachable; focus visible; no traps
- **Screen reader** — NVDA (Windows) + Firefox; VoiceOver (Mac/iOS) + Safari; test key flows
- **Zoom/Reflow** — 200% browser zoom; 320px width; 400% text-only zoom
- **Contrast** — Verify with Colour Contrast Analyser or browser DevTools
- **Reduced Motion** — `prefers-reduced-motion: reduce` honored; no flashing

### Accessibility Testing Checklist Per Component

| Component | Keyboard | Screen Reader | Focus | Contrast | Zoom | Motion |
|-----------|----------|---------------|-------|----------|------|--------|
| Button | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Link | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Input | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Select/Combobox | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Checkbox/Radio | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Modal/Dialog | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Menu/Dropdown | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Tabs | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Carousel | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Table | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Tooltip | ✓ | ✓ | ✓ | ✓ | ✓ | — |
| Toast/Alert | — | ✓ | — | ✓ | ✓ | — |

## Accessibility Annotations for Design System

Document for each component:
- **ARIA pattern** — Which WAI-ARIA Authoring Practices pattern implemented
- **Keyboard behavior** — Exact key mappings
- **Focus management** — Initial, trap, restore rules
- **Live region usage** — When, what, politeness
- **Required props** — `aria-label`, `aria-labelledby`, `aria-describedby` expectations
- **Test cases** — Happy path + error + edge cases

## Common Pitfalls to Avoid

- ❌ `div`/`span` with click handler instead of `<button>`/`<a>`
- ❌ `aria-label` overriding visible label (use `aria-labelledby`)
- ❌ Missing `alt` on images (empty alt is intentional, missing is error)
- ❌ Placeholder as label substitute
- ❌ Color-only error/success indication
- ❌ Focus outline removed via CSS (`outline: none` without replacement)
- ❌ Modal without focus trap or return focus
- ❌ Carousel auto-advancing without pause
- ❌ Toast disappearing before screen reader announces
- ❌ Custom select without full keyboard support
- ❌ Tooltips only on hover (not focus)
- ❌ Drag-and-drop without keyboard alternative
- ❌ CAPTCHA without accessible alternative
- ❌ `tabindex > 0` (breaks natural order)
- ❌ `role="button"` on non-interactive element

## Accessibility Statement Template

> **Accessibility Statement for [Product Name]**
>
> **Conformance**: WCAG 2.2 Level AA
>
> **Status**: [Fully conformant / Partially conformant / Non-conformant]
>
> **Known Issues**: [List any non-conformant items with remediation timeline]
>
> **Feedback**: [Email/form for accessibility barriers]
>
> **Testing Environment**: [Browsers, assistive tech, tools used]
>
> **Last Updated**: [Date]
>
> **Next Review**: [Date + 12 months]