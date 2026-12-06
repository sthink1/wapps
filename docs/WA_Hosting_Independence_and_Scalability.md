# Wonderful Apps — Hosting Independence and Scalability

**Date:** December 3, 2026  
**Version:** 1.0 — planning memorandum for owner review and manual adoption  
**Destination:** `docs/WA_Hosting_Independence_and_Scalability.md`

## 1. Decision and purpose

The owner requested that hosting independence and scalability be documented and considered now. These are forward-looking design objectives for Wonderful Apps (WA), including its browser/PWA application and Town Notice Native App (TNNA) backend. WA should be able to change hosting providers with reasonable effort and accommodate increasing activity without unnecessary redesign.

Consider these objectives during current hosting selection, new development, authorized corrections, design review and the future `refactor` project. Consideration begins now; implementation of new infrastructure or changes to existing code requires separate approval. This memorandum supplements, rather than replaces, existing standards and release requirements.

## 2. Hosting independence

- Prefer standard Node.js/Express, HTML/CSS/JavaScript, MySQL-compatible interfaces and reproducible npm lockfile builds. Verify the exact supported security-patched runtime on each host; retain a documented runtime baseline.
- Keep provider-specific startup, build, deployment and proxy configuration separate from business logic where practical. Avoid unnecessary proprietary hosting dependencies; document necessary exceptions and alternatives.
- Externalize environment-specific configuration and secrets; never embed credentials in source, logs or deployment artifacts. Preserve environment identity checks, production/test separation, TLS, access restrictions, cookie and origin protections.
- Keep application hosting and database hosting independently selectable when safe and economical. Document connectivity, outbound network restrictions, latency, connection budgets, backup/restore and database compatibility. Do not weaken database access controls for portability.
- Preserve owner-controlled GitHub branch selection, optional automatic deployment, immutable release identity, dependency installation, startup verification, logs and rollback. Test failure paths as well as successful deployment.
- Keep public assets separated from backend source, credentials, dumps and private files. Maintain stable public URLs/API contracts where possible, including TNNA, PWA cache transitions, DNS and certificates.
- Treat migration as a controlled operation with a verified target, isolated rehearsal, cutover and recovery plan. Keep provider-specific recovery limitations visible; a Git rollback alone does not restore database state or external effects.

## 3. Scalability objectives

Design new or authorized revised functionality so future capacity increases need not change ordinary user-visible behavior or security boundaries.

| Area | Consideration |
| --- | --- |
| Application processes | Prefer stateless request processing where appropriate; do not depend on one process for durable business or security state. |
| Authentication and abuse controls | Preserve token/session revocation, rate limiting, authorization and concurrency correctness across multiple instances. |
| Database | Bounded connection pools and queues, efficient queries, appropriate indexes, transactions and locking; total pool demand increases with instance count. |
| Scheduled work and external effects | Prevent duplicate jobs, email, writes and object-store effects through appropriate coordination and idempotency. Preserve approved mutation replay protections. |
| External APIs | Respect quotas, deadlines, retries and cost limits; cache only where privacy and freshness permit. ETF and geocoding providers may become bottlenecks independent of hosting. |
| Files and logging | Avoid dependence on a single server's ephemeral filesystem for durable data; protect sensitive logs and consider centralized diagnostics when warranted. |
| Availability and performance | Measure latency, error rates, startup delay, throughput, CPU, memory, database utilization and recovery behavior. Test WA and TNNA after idle periods. |
| Browser/PWA/native compatibility | Preserve API contracts, session behavior, asset compatibility and safe update/rollback when deploying multiple instances or changing hosts. |

These are design considerations, not findings that current WA violates them. Do not introduce distributed infrastructure, new databases, queues or caching solely in anticipation of hypothetical growth.

## 4. Growth strategy

| Stage | Approach | Evidence to move forward |
| --- | --- | --- |
| Initial use | One managed application service and suitable existing database; inexpensive, secure, recoverable hosting. | Baseline response times, idle behavior and essential workflow acceptance. |
| Growing adoption | Increase CPU/RAM where justified; optimize measured bottlenecks and adjust API/database capacity. | Sustained resource pressure, latency, errors or quota exhaustion. |
| Established use | Consider multiple instances and load balancing; verify shared state, concurrency, aggregate DB connections and coordinated jobs. | Controlled load and multi-instance tests; cost and reliability review. |
| Large-scale operation | Consider autoscaling, redundant infrastructure, database replication and disaster recovery appropriate to measured demand. | Owner-approved service objectives, load forecasts, recovery tests and budget. |

No user-count threshold, performance target, recovery-time objective or capacity claim is established by this memo. Define these from measured workloads and owner-approved acceptance criteria before scaling.

## 5. Apply to hosting evaluation now

Use the existing H01–H09 technical and P01–P04 payment screening criteria. Also consider the previously proposed H10 (availability without indefinite waiting) and H11 (managed OS maintenance/security); their formal adoption remains subject to owner confirmation. No standing payment method or automatic external charge is acceptable under the owner's prepaid-only requirement. Evaluate total costs, commercial-use terms, resource ceilings, upgrade paths, provider exit options, and the ability to export/restore data and reproduce deployments.

For H06, distinguish actual user-visible cold-start performance from whether a process stays continuously running. The proposed change to a measurable post-idle responsiveness requirement remains subject to owner approval; until then retain the original criterion and record actual behavior separately.

Render, HelioHost Morty and Hostinger are candidates discussed to date, not certified interchangeable hosts. Provider documentation and sales/support statements are preliminary evidence. Verify exact runtime, network connectivity, startup, branch deployment, dependency handling, public-file isolation, WA/TNNA workflows, logging and rollback in an approved isolated environment before migration. Do not connect a trial deployment to production databases or change DNS without separate authorization.

## 6. Apply to current and future WA work

During Step A of each relevant change, identify whether hosting portability or scalability is affected. Record the impact, evidence, tradeoffs and any deferred work. During Steps B–D, apply the existing verification, manual installation and acceptance process to the approved scope only. A change with no material hosting/scalability impact may record that conclusion briefly; no extra test cycle is required merely because this memorandum exists.

For the future `refactor` project, include a proportionate review of provider-specific dependencies, process-local state, security controls, jobs, database and API budgets, and deployment/recovery portability. Reconcile these objectives with `docs/WA_Refractor.md` before approving any expanded implementation scope. Preserve Phase 1 shared-function priority and deferred One Tree decisions unless explicitly changed by the owner.

The risk-based production-readiness program and its 40-hour planning ceiling remain unchanged. Preserve accepted results; repeat tests only for a specific relevant regression risk. Do not start a comprehensive scalability audit or standards-remediation program now. Material release blockers still require evidence-backed disposition and independent review under existing policy.

## 7. Governance and references

Read-only review on December 3, 2026 consulted the authoritative Drive root `README.md` (including November 19 refactoring and November 21 One Tree planning notes), and relevant sections of the following installed files:

- `standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` — especially CS-01, CS-02, CS-06, CS-09–CS-12.
- `standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` — especially WA-CORE-001, WA-DATA-001, WA-ENV-001, WA-CACHE-001, WA-SESSION-001 and WA-REVIEW-001.
- `standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md` — especially D13 and D14.
- `standard/WA_File_Development_and_Delivery_Process.md`, v1.1, November 19, 2026.

Retain the existing effective-status and precedence rules for standards. This memo does not designate draft standards effective, establish source compliance, or replace the authoritative refactoring plan. No source-level or database audit, hosting test or load test was performed for this planning document. No existing file, branch, service, database or production setting is changed or authorized by it.

### Suggested root README reference (for a separately approved update)

> **Hosting independence and scalability — planning objective, December 3, 2026:** Consider hosting portability and future capacity in current hosting decisions, authorized development and future refactoring. See `docs/WA_Hosting_Independence_and_Scalability.md`. Preserve existing functionality, security, accepted evidence and release priorities. Infrastructure changes, source corrections, migration and deployment require separate approval under the established A → B → C → D process.

The README reference is proposed wording only, not an installed or approved README replacement.
