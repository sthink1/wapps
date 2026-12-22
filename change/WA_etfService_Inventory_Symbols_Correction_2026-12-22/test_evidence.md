# Inventory-symbols correction verification — December 22, 2026
Step A owner approval, active etfService, 904fc71 plus installed uncommitted Phase 2/UI files. Consulted active README, Core v1.0, Detailed v0.4.1, D01–D14, process v1.2 B.1, CLAUDE.md, TechSummary.md, actual route, Compare consumer and previous tests. Fresh original SHA-256 match the already inspected installed source and prior install. December 21 dump is testing refresh baseline; no DB changes. D07-A five owner pass including ComparisonRequests: 1; prior D06 lower-membership live test deferred. Remains accepted.
## Executed independent tests
Node v24.24.0; actual route handler and SQL on in-memory SQLite (analogous schema, not live MySQL), synthetic rows, stubbed provider calls and route registration. Actual changed page functions executed in Node VM DOM/fetch fixture. No real provider requests or secrets. Actual existing regression suite targeted two relevant groups, unchanged dependencies from verified Phase 2. Browser launcher available but executable /usr/lib/chromium/chromium missing (chromium --version failed); actual visual and HTTP/MySQL integration pending Step D. Initial fixture failures were caused by CRLF delimiter extraction and comparing response object functions; fixed only tests, not delivered source. Final test results:

```text
$ node --check inv_candidate/routes/etf.js

$ node --test inv_tests/inventorySymbols.test.cjs
✔ IS-01/02/03: actual route SQL, positive/zero/negative/fractional holdings, duplicates and empty user (5.988016ms)
✔ IS-04: authenticated user scope, foreign query/body IDs ignored and mismatched join ownership excluded (2.723178ms)
✔ IS-05/06/07: registrations preserve auth, no provider readiness on new endpoint; safe DB failure (4.911084ms)
✔ IS-08/09: actual changed browser loader and rendering of both tables with cached and fresh data (4.620443ms)
✔ IS-10: original vs final full inventory route exact bytes and outputs; inventory-symbol list is original positive holdings set (6.715653ms)
✔ structural: exact sole URL replacement and route insertion; unchanged HTML/CSS/scripts, full existing routes and formulas (0.487942ms)
ℹ tests 6
ℹ suites 0
ℹ pass 6
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 119.589159

$ WA_TEST_CANDIDATE=inv_tests/overlay node --test --test-name-pattern=actual ETF route registration|actual original and revised ETF handlers worktests/etfPhase2.test.cjs
✔ actual ETF route registration and nine personal request references; manual routes ungated (2.934671ms)
✔ actual original and revised ETF handlers: comparison/inventory calculations, symbol save, quote and historical proxies (20.44026ms)
ℹ tests 2
ℹ suites 0
ℹ pass 2
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 113.390742

```

## Standard #1 results
3/3 exact source comparisons and forward/reverse patch reconstruction, 2/2 operational structural and impact comparisons, 6 new test groups plus 2 targeted prior regression groups passed; exact ZIP extraction, CRC and SHA verification and extracted-source test rerun before delivery. No unexplained source differences. Existing full inventory actual route response identical under fixture; positive/zero/negative/fractional, duplicate, different category, foreign ownership, no keys, query tampering, empty list and safe failure tested. Provider calls zero for new endpoint. Transport auth/no-store wiring source-checked; actual integration verification outstanding. No new backend provider behavior or cache changes.
Re-run new test using exact prior operational files under inv_original, verified Phase 2 server under candidate/server.js, WA_INV_ROOT pointing at package root. The targeted prior test is in installed Phase 2 evidence and depends on the earlier originals and unchanged service; no operational dependency. See INSTALL.md for Step D.
