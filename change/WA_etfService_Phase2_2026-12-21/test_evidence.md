# Phase 2 — independent functional and regression evidence
Date: December 21, 2026. Baseline: authoritative development Drive, exact hashes in individual per-file reports. Dump SHA-256 70a864946c602d15eaddf1e26898c2c112769847cdd8b60f67fd1b81cfbf2669 (74 tables; exact AppT/SubscriptionPlanT rows confirmed). No dump, keys, original files or production rows included.

## Independent environment
Node v24.24.0; synthetic keyring and synthetic provider keys; in-memory query fixtures (not SQL server); injected HTTP provider responses (not live API), actual Node crypto, actual candidate modules and handler functions under mock router registration; original comparison/inventory/symbol/proxy functions loaded in separate scratch. Actual browser JavaScript executed with simulated DOM, session and fetch APIs. No production or test database access. Live node server not run here; dependencies not installed in isolated scratch. Browser attempted using Playwright and /usr/bin/chromium; launch failed: executable /usr/lib/chromium/chromium absent (exit 127). Real browser/layout/PWA tests NOT passed. MySQL/MariaDB executable not available; DDL and FK behavior not executed, only static verification, simulated records and dump schema review. These limitations remain for owner-controlled Step D.

## Results (14 grouped tests)
- P2-01 simulated composite user/provider data, dynamic fourth provider, missing/invalid state; actual SQL static assertions, not live migration or FK test.
- P2-02 actual unchanged subscription service against simulated AppT updated row: Standard denied, Premium/Platinum/Diamond allowed, development trial allowed in development, expired/disabled trial denied, administrator override preserved.
- P2-03 actual credential service with all three simulated providers: save, valid/invalid replacement, compare, test, removal, incorrect response, no plaintext in status; UI script checks controls and messages.
- P2-04 actual home handler and ETF menu script with readiness and session fixtures; three destinations gated, both modal paths present, stale session rejected, Family Tree dispatcher remains source-equivalent. Route registration applies provider middleware to six external routes, none of the manual routes.
- P2-05 exact original vs candidate handlers under identical simulated market data/SQL: comparison, inventory, symbol insertion and quote/historical proxy body equality. Nine personal provider calls; shared env key reads eliminated in final. Unchanged category and transaction route source is covered by complete diff, not repeated end-to-end DB testing.
- P2-06 actual Node AES-256-GCM round trip, unique IV, wrong key/tag and cross-user/provider row tampering fail; browser key inputs cleared, simulated storage contains only WA session, headers not URLs. No actual MySQL log/dump/browser storage examination.
- P2-07 actual service route handler tests: unauthenticated, Origin, malformed key, bounded attempts; scoped user fixture, second user isolation, credential revision and delayed failure guard. Existing Express web authentication and subscription middleware preserved and mount order verified. Real HTTP authentication/entitlement retest pending.
- P2-08 actual provider adapter tests: explicit rejection, quota, plan limitation, malformed response, timeout and 200-invalid Tiingo; preserved credential on transient failures. Cache repeated compare and sort hit, separate user and credential revision miss, explicit bypass. Cache TTL and country-independent timing logic verified by source; actual expiry via clock not independently exercised. No provider requests in readiness or compare-key operation. No persistent market data; direct provider proxies excluded from usage accounting; ordinary WA application and record usage retained.

Provider documentation reviewed: Tiingo connecting endpoint and developer program, Finnhub API authentication/quote docs, Massive Stocks plan, authorization and domain migration docs. Massive canonical API host api.massive.com, documented transition from api.polygon.io. Provider verification is treated as budget-consuming absent documented exemption. This candidate does not establish third-party licensing permission, guarantee free-tier capacity or validate real response variations beyond tested fixture shapes. Owner previously elected not to seek written clarifications.

## Source and package evidence
8 revised operational files plus 1 documentation replacement: complete unified diffs and per-file reports; every forward and reverse patch reconstructed exact bytes. 3 new operational files. 10 JS/HTML files syntax checked (all inline scripts too); SQL static checks reviewed. HTML unique ID checks PASS; no actual responsive visual rendering. No unexplained source difference. All test scripts are supplied to reproduce the fixture checks with original files retained separately (never deliver originals). 
Run from scratch containing separate original/ and candidate/ directories using `node --test worktests/etfPhase2.test.cjs worktests/etfUi.test.cjs`; set WA_TEST_CANDIDATE to extracted ZIP directory for exact final check. Node >=24 required. The scripts are independent from installed Node modules but need original baseline source for comparison/subscription tests. Original source not in ZIP by design. 

## Step D outstanding
Before any live DB mutation, owner separately authorizes test-only migration and key setup. Confirm explicit test DB, count, original AppT row. Install and verify exact candidate hashes. Real MySQL DDL, foreign keys, delete cascade, user isolation, local browser full flow, actual provider valid/invalid/test/compare/replace/remove, direct unauthorized and nonentitled HTTP checks, real cache behavior, and current price comparison/inventory equivalence remain owner-controlled. Do not generate unnecessary live API requests or repeat unrelated WA acceptance. Preserve Phase 1 results; revised service routes justify targeted integration retesting. Commit, sync, merge, Render deploy and production DB mutation require independent authorization.

## Actual Node test output
```text
✔ AES round trip, random IV, ciphertext, version, mismatch, cross-account/provider and tag tampering (5.12314ms)
✔ all providers save, status only metadata, dynamic rule, no verification on status or compare (8.650526ms)
✔ invalid replacement retains original, saved key can be tested and replaced, removal affects readiness (3.469351ms)
✔ provider limits, plan denial, malformed response and timeout preserve credentials (3.695876ms)
✔ user isolation, provider header routing, no fallback, revision changes and old rejection cannot overwrite replacement (4.140374ms)
✔ wrong keyring and corrupt ciphertext fail readiness safely (0.921836ms)
✔ actual service route handlers: login, origin, malformed input, compare, rate limit, no-store (3.257336ms)
✔ actual ETF route registration and nine personal request references; manual routes ungated (4.597061ms)
✔ actual original and revised ETF handlers: comparison/inventory calculations, symbol save, quote and historical proxies (20.792457ms)
✔ actual existing subscription service reads fixture migrated AppT and enforces Premium and development entitlement (1.216001ms)
✔ server mount ordering and proxy analytics exception (1.111106ms)
✔ actual ETF Services browser script with DOM fixture, dynamic cards, all actions and no key returning to UI (18.475393ms)
✔ actual menu script: all three destinations guarded, fail closed, direct navigation when ready (5.043943ms)
✔ actual Home ETF handler and Family Tree dispatch source: both readiness paths and stale session (2.866927ms)
ℹ tests 14
ℹ suites 0
ℹ pass 14
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 263.262259

```
