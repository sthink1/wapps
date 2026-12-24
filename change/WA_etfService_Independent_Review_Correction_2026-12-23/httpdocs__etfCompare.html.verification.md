# httpdocs/etfCompare.html — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `47f3181e31f5ea2f50fb709c2a2eba442595a0aa64e991c7982b9c5802a6074e`
Candidate SHA-256: `987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94`

## All changed hunks and authorization
- @@ -276,7 +276,14 @@: C03: map allowlisted error codes to safe user-visible message, fallback HTTP status.
- @@ -337,11 +344,16 @@: C07: null-prototype cache, request coverage, generation/session validation, TTL.
- @@ -353,15 +365,21 @@: C07: cache coverage and reset both cached data and full display state.
- @@ -369,14 +387,23 @@: C07: validate session and generation, reuse wider coverage and render via preserved full dataset.
- @@ -404,14 +431,20 @@: C03/C07: ignore stale results, do not cache partial response, show warning, render full dataset through sort/limit.
- @@ -420,7 +453,7 @@: C03/C07: suppress stale failure dialog.
- @@ -696,14 +729,6 @@: C07: remove wrapper that previously overwrote full dataset on every render.
- @@ -730,7 +755,9 @@: C07: row coverage checks and fetch insufficient coverage.
- @@ -740,8 +767,8 @@: C07: copy full data before sorting/limiting to preserve cached rows.
- @@ -760,6 +787,13 @@: C07: page restore reload and storage/account change cache clearing.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
HTML tag/attribute sequence exact (213 tokens), embedded CSS exact, script references exact; all embedded JS parsed. Named functions preserved: 27; added []; removed []. Changed anonymous handlers are traced by hunk, not inferred from enumeration.

browser: 1 simulated-control test coverage/sort/partial/account; phase normal comparison calculations; local real browser cache and highlighting pending.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

