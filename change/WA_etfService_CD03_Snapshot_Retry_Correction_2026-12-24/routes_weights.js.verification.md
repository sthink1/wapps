# routes/weights.js — original-to-final verification

Authority: exact current WonderfulAppsRender Drive file (read only). Owner-approved focused CD-03 Step A, 2026-12-24. Prior December 23 correction retained. Core CS-06/CS-12, Detailed DATA-001 and delivery v1.2 §B.1 apply; no D01–D14 policy changes.

- Original SHA-256: `e9e261eed8b60bedefb3f5efd6b7443c91de51f35abb3ab5681671582ad64582`
- Final SHA-256: `f1d60708292e0e796f3795b4322b6b86a71d9a97db0f7afd1bf5dcc95a9b137a`
- Entire comparison: attached complete unified diff; exact forward and reverse reconstruction PASS, including line endings.
- All changed lines classified as authorized direct implementation or necessary support/documentation. Unexplained differences: zero.

**Hunks:** original and final line 7 adds import of opt-in helper; line 178 switches POST / create; line 405 switches PUT /:userWeightId/full. All other lines byte-identical. The old helper remains imported for three unrelated handlers. No handler, route registration, validation, authentication, response, SQL string or parameter is removed; no HTML/CSS. Both opted-in callbacks contain only transaction-scoped queries, sequence allocation and local calculations; HTTP responses occur outside the callback. Re-evaluation uses a new transaction, not a partial replay. User/weight ownership predicates, activity creation/linking, DateWeight validation, duplicate detection and response shapes remain as before.
**Tests:** actual create and full-update handler callbacks exercised with staged writes, injected snapshot conflict, success after rollback, exact SQL/argument and response equivalence to original normal success, exhaustion and commit failure, validation rejection and route inventory. Real full-update/creation and related record checks remain Step D. SQL execution is simulated.

Rollback: exact pre-install copy, as described in install/INSTALL.md. No automated authoritative file writes.
