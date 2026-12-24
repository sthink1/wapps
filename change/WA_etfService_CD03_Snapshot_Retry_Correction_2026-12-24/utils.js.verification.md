# utils.js — original-to-final verification

Authority: exact current WonderfulAppsRender Drive file (read only). Owner-approved focused CD-03 Step A, 2026-12-24. Prior December 23 correction retained. Core CS-06/CS-12, Detailed DATA-001 and delivery v1.2 §B.1 apply; no D01–D14 policy changes.

- Original SHA-256: `67d80f9b52774a9f4513fde0673efc2d7a0918c577c273aef910f91f9ad169a8`
- Final SHA-256: `cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556`
- Entire comparison: attached complete unified diff; exact forward and reverse reconstruction PASS, including line endings.
- All changed lines classified as authorized direct implementation or necessary support/documentation. Unexplained differences: zero.

**Hunk original 50–57 → final 50–97:** adds a separate database-only callback wrapper and one export. Lines 53–55 document opt-in use; 56–67 obtain a fresh pooled connection, begin, mark callback/commit phases and return only after commit. Lines 68–79 roll back, destroy on failed rollback, and gate replay to callback-phase ER_CHECKREAD only, with attempts capped at four total. Lines 80–88 release/discard before retry delay; fixed safe log, exponential 25/50/100 ms plus 0–49 ms jitter. Lines 89–95 close helper and export it. Existing legacy withTransaction, DB error handling, logger import, holiday dates and exports otherwise unchanged.
**Functional impact:** only explicit callers opt in; no shared caller silently changes. No network/HTTP response side effect inside a replayed callback. Unknown/failed commit never replayed, including an ER_CHECKREAD reported by commit. Failed rollback is propagated and connection destroyed rather than reused. Total scheduled retry delay 175–322 ms excluding DB time; no connection held in delay. Unknown errors and non-target SQL errors retain existing route error translation. Tests: normal, partial write rollback and retry, fourth attempt success/exhaustion, non-retry error classes and acquire/begin/commit errors, rollback failure, legacy equivalence, unexpected null error. SQL engine behavior remains to be validated in Step D.

Rollback: exact pre-install copy, as described in install/INSTALL.md. No automated authoritative file writes.
