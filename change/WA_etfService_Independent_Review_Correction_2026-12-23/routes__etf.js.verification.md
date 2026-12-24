# routes/etf.js — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `6064abd5d0679ad90ba1d70cebbf9563d265268c2c87eed8f1813cc77a565200`
Candidate SHA-256: `ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688`

## All changed hunks and authorization
- @@ -5,13 +5,45 @@: C01/C03/C04: per-request quota tracking, fatal classification, bounded map and safe partial metadata; no new external hosts or keys.
- @@ -264,15 +296,18 @@: C01: symbol lookup and ownership precheck before provider call; short locked recheck/insert, response after commit.
- @@ -298,12 +333,20 @@: C01: symbol insert duplicate/category recheck and response after committed insert.
- @@ -447,8 +490,8 @@: C01/C03: comparison initializes request quota state; no leased transaction during external calls.
- @@ -460,7 +503,7 @@: C01: comparison uses pool SELECT, then releases before provider calls.
- @@ -514,22 +557,17 @@: C03/C04: fatal rejection stops; bounded Tiingo enrichment; preserve historical calculations.
- @@ -565,7 +603,7 @@: C03: plan/quota allowed to fall back; mark failed to prevent complete cache.
- @@ -634,8 +672,7 @@: C03/C04: partial response metadata only for incomplete comparison; normal response unchanged.
- @@ -779,14 +816,14 @@: C02: lock symbol, use caller transaction for purchase sequence.
- @@ -797,9 +834,8 @@: C02: purchase success emitted after commit; stock split wording preserved.
- @@ -837,7 +873,7 @@: C02: serialize sale on same symbol.
- @@ -862,7 +898,7 @@: C02: sale allocation uses same transaction.
- @@ -872,8 +908,8 @@: C02: sale success emitted after commit.
- @@ -927,10 +963,11 @@: C01/C03: inventory pool query before provider calls; track quota/failure.
- @@ -959,7 +996,7 @@: C04: bounded inventory provider work.
- @@ -969,7 +1006,8 @@: C03: Finnhub plan/quota/outage fallback; definitive rejection remains fatal.
- @@ -990,7 +1028,8 @@: C03: Tiingo failure marks incomplete; no unsafe provider error exposed.
- @@ -1021,12 +1060,8 @@: C03/C04: return bounded results and safe partial metadata; original inventory arithmetic preserved.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Node syntax parsed; route registration inventory identical (22). Named functions preserved: 11; added ['boundedMap', 'fatalCredentialFailure', 'partialResult', 'worker']; removed []. Changed anonymous handlers are traced by hunk, not inferred from enumeration.

phase: 11 tests including normal baseline equivalence, cache isolation, partial, quota stop and definitive rejection; sequence: buy/sell paths. Real MariaDB concurrent locking and live provider tests pending.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

