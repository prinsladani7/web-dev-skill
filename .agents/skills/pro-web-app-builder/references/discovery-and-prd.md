# Discovery and Product Requirements (PRD)

## Pre-Build Discovery Checklist

Before choosing a stack or UI style, clarify:

1. **Users & Jobs**: Who is the primary user? What job are they trying to complete? What does success mean?
2. **Business Model**: Brochure, lead generation, subscription, transaction commission, marketplace, internal workflow, regulated service?
3. **Jurisdictions**: Which regions are targeted? Where are the company, users, processors, and hosting regions located?
4. **Data Categories**: What data is collected: identity, contact, location, financial, health, children, employee, authentication, behavioral, uploaded documents?
5. **Real-World Actions**: What actions create real-world consequences: charge, refund, booking, approval, account deletion, message publication, role change, export?
6. **Platform Requirements**: What must work on mobile, slow networks, assistive technology, and older supported browsers?
7. **Service Expectations**: Peak traffic, uptime target, RPO/RTO, support hours, retention, incident response owner?
8. **Integrations**: Which integrations are essential vs optional? What happens when each is unavailable?
9. **Content & Assets**: What content and assets are owned, licensed, user-generated, or sourced from third parties?
10. **Out of Scope**: What is explicitly out of scope for the first release?

## Requirements & Acceptance Criteria Pattern

**Story**: As a [role], I want [action], so that [outcome].

**Acceptance Criteria (Given / When / Then)**:
- Given [valid state], when [authorized action], then [observable result].
- Given [unauthorized user/resource], when [attempt], then access is denied and no data changes.
- Given [invalid input], when submitted, then schema and business-rule validation return a safe actionable error.
- Given [dependency timeout], when action is attempted, then the UI communicates state and avoids duplicate side effects.
- Given [mobile/keyboard/screen reader], when the flow is used, then controls remain operable and understandable.
- Evidence: [test name, manual test, screenshot, log, approval].

## Task Sizing & Planning Rules

- Prefer **vertical slices** that deliver a complete user journey, including validation, authorization, errors, and tests.
- Keep tasks small enough to review independently; split UI, API, DB migration, observability, and release work when they are not safely reviewable together.
- Use dependencies explicitly: schema migration before API, API before UI integration, test fixtures before E2E.
- Do not silently skip a failed test or rewrite tests merely to make a build green. Explain any justified test change.
- Keep a decision log for material trade-offs, especially authentication, tenant isolation, payment flow, data retention, and vendor selection.

## PRD / Feature Specification Template

```
Feature name / owner / target release:
User problem and expected outcome:
Personas / roles affected:
User story:
Functional requirements:
Business rules and state transitions:
Non-functional requirements: security, performance, accessibility, reliability, privacy
Data collected / stored / shared / deleted:
API and integration dependencies:
Happy path and edge cases:
Loading / empty / error / offline states:
Acceptance criteria (Given / When / Then):
Analytics events and privacy review:
Rollout, feature flag, rollback:
Open questions / risks / approver:
```

## Project Brief Template

```
Product / working name:
Problem statement:
Target users and primary jobs-to-be-done:
Business model and value proposition:
Success metrics (baseline, target, measurement):
Primary user journeys:
Product type(s):
Target countries / jurisdictions:
Data categories and sensitivity:
Integrations / vendors:
Accessibility and language requirements:
Traffic / availability / RPO / RTO assumptions:
Budget / team / delivery constraints:
In scope / out of scope:
Risks and assumptions:
Decision owners and approval gates:
```

## Persona & Jobs-To-Be-Done Template

```
Role / segment (avoid stereotyping):
Context and environment:
Primary job to be done:
Trigger / motivation:
Current workaround:
Desired outcome:
Barriers / accessibility needs:
Trust / privacy concern:
Evidence source (interview, observation, analytics):
Confidence level and assumptions:
```

## Sitemap & User Flow Template

```
Public routes:
Authenticated routes:
Admin routes:
Legal / policy routes:
Content taxonomy:
Critical flow: entry -> action -> validation -> confirmation -> recovery
Permissions at each step:
Failure / cancellation / timeout branches:
Deep link / refresh / browser back behavior:
```