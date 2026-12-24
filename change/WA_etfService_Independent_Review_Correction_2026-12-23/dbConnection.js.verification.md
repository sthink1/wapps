# dbConnection.js — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `a08207d21ffe6a1723c82329c9adb36dbf8ee158f34b603058b6cb7ffad7e717`
Candidate SHA-256: `461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60`

## All changed hunks and authorization
- @@ -86,38 +86,27 @@: C02: replace standalone update/conditional insert with atomic upsert + select; caller-owned connection shares transaction, standalone retains lifecycle.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Node syntax parsed; route registration inventory identical (0). Named functions preserved: 1; added ['allocate']; removed []. Changed anonymous handlers are traced by hunk, not inferred from enumeration.

sequence: 8 tests including mocked bound pools 1/5, commit failure and caller-owned sequence. Engine row locks pending.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

