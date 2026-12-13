# Privacy and Legal Compliance

## Regulatory Frameworks

- **GDPR** (EU) — Lawful basis, data subject rights, DPIA for high-risk processing, processor agreements, breach notification (72h), cross-border transfer mechanisms
- **CCPA/CPRA** (California) — Sale/opt-out, sensitive personal information limits, children's data, contractor vs service provider distinctions
- **LGPD** (Brazil) — Legal bases, DPO, international transfer, data subject rights, incident notification
- **PIPEDA** (Canada) — Consent, accountability, breach reporting, cross-border flow
- **COPPA** (US Children) — Verifiable parental consent for under 13, limited collection, parental rights
- **HIPAA** (US Health) — PHI handling, BAA with processors, minimum necessary, breach notification
- **PCI DSS** (Payments) — Scope determination with QSA, card data handling, tokenization, network segmentation
- **ePrivacy / PECR** (EU/UK) — Cookie consent, marketing consent, communication confidentiality
- **State Privacy Laws** — Virginia (VCDPA), Colorado (CPA), Connecticut (CTDPA), Utah (UCPA), Montana, Oregon, Texas, Delaware, Iowa, Nebraska, New Hampshire, New Jersey — opt-out mechanisms, sensitive data, DPIA triggers vary

## Data Inventory & Mapping

| Data Category | Examples | Lawful Basis / Consent | Retention | Processor Agreements | Cross-Border | DPIA Required |
|---------------|----------|------------------------|-----------|---------------------|--------------|---------------|
| Account identity | Email, name, phone, profile | Contract / Legitimate interest | Account life + legal | Yes | SCC/adequacy | If profiling |
| Authentication | Hashed passwords, MFA secrets, sessions | Contract / Legal obligation | Active + revocation window | Yes | SCC/adequacy | No |
| Payment | Tokenized refs, billing address, invoices | Contract / Legal obligation | 7-10 years (tax) | Yes (PCI) | SCC/adequacy | If new tech |
| Usage / analytics | Events, paths, feature flags | Legitimate interest / Consent | 13-26 months | Yes | SCC/adequacy | If profiling/AI |
| Communications | Support tickets, chat, email | Contract / Legitimate interest | Business need + legal | Yes | SCC/adequacy | If automated decision |
| Content / uploads | Documents, images, files | Contract / Consent | User-controlled + legal | Yes | SCC/adequacy | If sensitive content |
| Health / biometric | Health records, face/voice prints | Explicit consent / Legal | Regulated schedule | Yes (BAA) | Restricted | Yes |
| Children's data | Age, guardian contact, activity | Parental consent (COPPA/GDPR Art 8) | Minimal necessary | Yes | Restricted | Yes |
| Employment / HR | Candidate, employee, contractor data | Legal obligation / Contract | Regulated | Yes | SCC/adequacy | Often |

## Consent Management

- **Granular**: Separate consent for analytics, marketing, personalization, third-party sharing, AI training
- **Freely Given**: No dark patterns, no pre-ticked boxes, no consent walls for core service (where regulation requires)
- **Informed**: Plain language, specific purposes, identified controllers/processors, withdrawal method
- **Revocable**: Easy withdrawal at any time; withdrawal does not affect prior lawful processing
- **Recorded**: Timestamp, version, scope, IP/user-agent for audit trail
- **Age-Gated**: Verify age before consent; parental consent flow for children per jurisdiction

## Data Subject Rights Implementation

| Right | GDPR | CCPA/CPRA | Implementation Notes |
|-------|------|-----------|---------------------|
| Access | Art 15 | §1798.100 | Export all data in machine-readable format; include metadata, inferences, sources |
| Rectification | Art 16 | §1798.105 | Correct inaccurate data; propagate to processors |
| Erasure | Art 17 | §1798.105 | Delete unless legal obligation, public interest, or defense of claims; cascade to backups/processors |
| Restriction | Art 18 | — | Suppress processing while verifying accuracy/objection |
| Portability | Art 20 | §1798.100 | Structured, commonly used format; direct transmission where feasible |
| Objection | Art 21 | §1798.120 (opt-out sale/share) | Stop direct marketing immediately; balance test for legitimate interest |
| Automated Decision | Art 22 | — | Human review, explanation, contest rights for significant effects |
| Limit Sensitive Data | — | §1798.121 | Opt-out of sensitive personal information use/disclosure |

## Privacy by Design Checklist

- [ ] Data minimization — collect only what is necessary for declared purpose
- [ ] Purpose limitation — no secondary use without new lawful basis/consent
- [ ] Storage limitation — automated deletion/anonymization per schedule
- [ ] Accuracy — user correction path; periodic review prompts
- [ ] Integrity & confidentiality — encryption in transit/rest; access controls; audit logs
- [ ] Accountability — DPO/contact; records of processing activities (ROPA); DPIA for high-risk
- [ ] Transparency — privacy notice at collection point; layered notice; language accessibility

## Cookie & Tracker Compliance

- **Strictly Necessary**: No consent required (session, auth, security, load balancing, fraud prevention)
- **Preferences**: Consent required (language, region, UI customization)
- **Analytics/Statistics**: Consent required (unless anonymized and no profiling per jurisdiction)
- **Marketing/Advertising**: Explicit consent required (personalized ads, retargeting, cross-site tracking)
- **Social Media**: Consent required (embed widgets, share buttons that track)
- **Implementation**: CMP with granular toggles; respect GPC (Global Privacy Control); block before consent; re-scan periodically

## Vendor / Processor Management

- **DPA Required**: Every processor handling personal data on your behalf
- **Key DPA Terms**: Processing scope, security measures, sub-processor notification/consent, data subject assistance, breach notification, deletion/return on termination, audit rights, cross-border transfer mechanism
- **Due Diligence**: Security certifications (SOC 2, ISO 27001), penetration tests, breach history, financial stability
- **Sub-processors**: Maintain register; notify customers of changes; objection period
- **International Transfers**: SCCs, adequacy decisions, binding corporate rules; assess importer laws (Schrems II)

## Data Breach Response

1. **Detect** — Monitoring, alerts, user reports, processor notifications
2. **Contain** — Isolate affected systems; preserve evidence
3. **Assess** — Scope, categories, data subjects, likely risk to rights/freedoms
4. **Notify Supervisory Authority** — Within 72 hours (GDPR) / without unreasonable delay (others); include nature, categories, approximate numbers, DPO contact, likely consequences, measures taken
5. **Notify Data Subjects** — If high risk to rights/freedoms; clear language, steps to protect themselves
6. **Document** — Full incident record regardless of notification threshold
7. **Remediate** — Root cause, control improvements, verification

## AI/ML Privacy Considerations

- **Training Data**: Lawful basis for personal data in training sets; anonymization/pseudonymization; opt-out mechanisms
- **Inference Data**: Model outputs that reveal personal data are personal data
- **Automated Decisions**: Right to human review, explanation, contest (GDPR Art 22)
- **Model Inversion/Membership**: Assess re-identification risk; differential privacy where appropriate
- **Vendor Models**: DPA with model provider; data processing addendum; data residency

## Legal Pages Checklist

- [ ] Privacy Policy — layered, accessible, up-to-date, jurisdiction-specific addenda
- [ ] Terms of Service / Terms of Use — governing law, dispute resolution, liability limits, acceptable use, termination
- [ ] Cookie Policy / Notice — categories, purposes, durations, third parties, withdrawal
- [ ] Data Processing Addendum (DPA) — for B2B customers
- [ ] Sub-processor List — published and updated
- [ ] Security Whitepaper / Trust Page — certifications, practices, contact
- [ ] Acceptable Use Policy — for platforms with user-generated content
- [ ] Community Guidelines / Content Policy — for social/marketplace products
- [ ] DMCA / Copyright Agent — for UGC platforms
- [ ] Accessibility Statement — WCAG conformance level, known gaps, feedback channel

## Compliance Evidence Package

Maintain for audit/regulator requests:
- ROPA (Record of Processing Activities)
- DPIAs for high-risk processing
- DPA inventory with sub-processor register
- Consent records (granular, timestamped, versioned)
- Data subject request logs (received, acknowledged, completed, exceptions)
- Breach register (all incidents, notifications, outcomes)
- Security controls documentation (technical/organizational measures)
- Training records (privacy, security, incident response)
- Vendor due diligence files
- Retention schedule with disposal logs