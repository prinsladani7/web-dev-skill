# ADR-[NNN]: [Short Title in Sentence Case]

## Status
[Proposed | Accepted | Superseded | Deprecated]

> **Supersedes**: ADR-[NNN] (if applicable)
> **Superseded by**: ADR-[NNN] (if applicable)

## Context

### Problem Statement
[What problem are we solving? Why now? What happens if we don't solve it?]

### Requirements
| Requirement | Target | Priority |
|-------------|--------|----------|
| [Requirement 1] | [Measurable target] | [P0/P1/P2] |
| [Requirement 2] | [Measurable target] | [P0/P1/P2] |
| [Requirement 3] | [Measurable target] | [P0/P1/P2] |

### Constraints
- [Technical constraint 1]
- [Technical constraint 2]
- [Organizational constraint 1]
- [Budget/timeline constraint]
- [Team expertise constraint]

### Assumptions
- [Assumption 1]
- [Assumption 2]

## Decision

**We will use [Technology/Approach] for [purpose].**

### Architecture
```mermaid
graph TB
    A[Client] --> B[Component 1]
    B --> C[Component 2]
    C --> D[Data Store]
    B --> E[External Service]
```

### Technology Choices

| Component | Choice | Rationale |
|-----------|--------|-----------|
| [Category 1] | [Technology] | [Why this choice] |
| [Category 2] | [Technology] | [Why this choice] |
| [Category 3] | [Technology] | [Why this choice] |
| [Category 4] | [Technology] | [Why this choice] |

### Data Flow

1. **[Step 1]**: [Description]
2. **[Step 2]**: [Description]
3. **[Step 3]**: [Description]
4. **[Step 4]**: [Description]

### [Key Technical Aspect - e.g., Conflict Resolution / Security Model / Scaling Strategy]

[Detailed explanation of how this aspect works in the chosen architecture]

## Alternatives Considered

### 1. [Alternative Name]
| Pros | Cons |
|------|------|
| [Pro 1] | [Con 1] |
| [Pro 2] | [Con 2] |

**Why not chosen**: [Primary reason]

### 2. [Alternative Name]
| Pros | Cons |
|------|------|
| [Pro 1] | [Con 1] |
| [Pro 2] | [Con 2] |

**Why not chosen**: [Primary reason]

### 3. [Alternative Name]
| Pros | Cons |
|------|------|
| [Pro 1] | [Con 1] |
| [Pro 2] | [Con 2] |

**Why not chosen**: [Primary reason]

## Consequences

### Positive
- **[Benefit 1]**: [Explanation]
- **[Benefit 2]**: [Explanation]
- **[Benefit 3]**: [Explanation]

### Negative
- **[Drawback 1]**: [Explanation and mitigation]
- **[Drawback 2]**: [Explanation and mitigation]
- **[Drawback 3]**: [Explanation and mitigation]

### Risks & Mitigations

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| [Risk 1] | [Low/Medium/High] | [Low/Medium/High/Critical] | [Mitigation strategy] |
| [Risk 2] | [Low/Medium/High] | [Low/Medium/High/Critical] | [Mitigation strategy] |
| [Risk 3] | [Low/Medium/High] | [Low/Medium/High/Critical] | [Mitigation strategy] |
| [Risk 4] | [Low/Medium/High] | [Low/Medium/High/Critical] | [Mitigation strategy] |

## Implementation Plan

### Phase 1: [Phase Name] (Week 1-2)
- [ ] [Task 1]
- [ ] [Task 2]
- [ ] [Task 3]

### Phase 2: [Phase Name] (Week 3)
- [ ] [Task 1]
- [ ] [Task 2]

### Phase 3: [Phase Name] (Week 4)
- [ ] [Task 1]
- [ ] [Task 2]
- [ ] [Task 3]

### Phase 4: [Phase Name] (Week 5)
- [ ] [Task 1]
- [ ] [Task 2]
- [ ] [Task 3]

## Monitoring & Observability

| Metric | Target | Alert Threshold | Dashboard |
|--------|--------|-----------------|-----------|
| [Metric 1] | [Target] | [Threshold] | [Dashboard name/panel] |
| [Metric 2] | [Target] | [Threshold] | [Dashboard name/panel] |
| [Metric 3] | [Target] | [Threshold] | [Dashboard name/panel] |
| [Metric 4] | [Target] | [Threshold] | [Dashboard name/panel] |

### Key Logs to Monitor
- `[Log pattern 1]` - [What it indicates]
- `[Log pattern 2]` - [What it indicates]

### Synthetic Checks
- `[Check name]` - [Frequency] - [Expected result]

## References

- `[Link 1](https://example.com)` - [Description]
- `[Link 2](https://example.com)` - [Description]
- `[Link 3](https://example.com)` - [Description]
- `[Internal doc](./related-doc.md)` - [Description]

## Changelog

- [YYYY-MM-DD]: Initial version ([Author(s)])
- [YYYY-MM-DD]: [Change description] ([Author])

---

*Template from: [templates.md](../references/templates.md) — ADR Template*
*Related: [PRD](../examples/sample-prd.md), [Threat Model](../examples/sample-threat-model.md), [Risk Register](risk-register.template.csv)*