# Phase 1 — independent bounded test evidence, December 21, 2026

Baseline: etfService / 904fc71; active Google Drive WonderfulAppsRender, exact original server.js and etf.html hashes matched. Owner confirmed staging database identity and 74 tables; explicitly directed that previous WA application baseline tests not be repeated.

## Evidence

- Node v24.24.0 in independent scratch environment (not production Node v24.22.1); syntax checks for all operational JS and test script passed.
- Exact original-to-final comparison, reversal byte equality, CRLF preservation and two annotated hunks per replacement passed; unique new HTML IDs, three provider controls and shared script load order checked.
- 14 grouped independent checks passed in test-output.txt. All upstream responses and user/session fixtures synthetic; no actual provider, database, Render, Google Drive or GitHub writes, no usage of real credentials. Handler invocation and frontend DOM event simulation are not an Express integration or real-browser result.
- Optional Playwright browser suite was attempted. Chromium launcher failed because the browser executable under /usr/lib/chromium was absent. Browser tests did not execute; no browser screenshot, visual, mobile or real auth/entitlement claim. Test suite includes optional Chromium test path using local isolated HTTP and actual shared WA transport with synthetic session, not production. No dependency installation was attempted.
- Existing SW caches only allowlisted static pages/assets, ignores non-GET and Authorization headers. New page/module not in allowlist; authenticated POST never cached. New route uses existing /etf no-store guard (including central error early /etf path protection). No SW changes.
- WA browser API facade inspected; POST not automatically replayed on 401. Existing morgan access error log omits URLs and does not log request body or headers. New route does not log secrets, responses, or exceptions. New page intentionally omits ordinary usage-tracking script to avoid recording provider setup activity; existing page tracking and endpoints untouched.
- No saved status or key after reload; input cleared upon submission, pagehide, session change. Example provider errors mapped to safe local messages. Input accepts printable non-space ASCII, 1–512 chars, no token format assumptions; only Tiingo test supported.
- External account links navigate to official provider site in new tab with no referrer. Tiingo setup follows provider documented account signup and token-page steps; no automation or password request. Finnhub/Massive instructions only, no integration/validation.
- Provider and plan labels are scoped trial display copy. The separate ServicePlanT/ServicePlanResourceT tracking work remains deferred.

## Remaining verification in Step D

On local development test origin and authorized test account:
1. ETF menu new button, previous controls unchanged; all three setup buttons open provider-specific accessible modal; Close/Escape, focus return, mobile layout. No need to repeat accepted categories/activity calculations.
2. Signed-out/expired/missing web access and ordinary authenticated account without ETF entitlement: protected POST denied, provider not contacted, no secrets displayed/logged; use synthetic or owner-approved test identity.
3. Post malformed body on test only; no-store on 400, success, 401/403, provider failures. No real tokens in URLs, Console, browser storage, cache, logs, test artifacts. Verify test environment configured before startup. Verify provider input cleared and status not persisted; check one valid user-owned Tiingo token using the test page and one intentionally invalid token; no production/global key fallback.
4. Do not send actual key in screenshots, chat or test code. Enter it only in the local WA page after the owner reviews install; prefer the dedicated trial credential if allowed by provider and personal account rules. No saved API key or market data. Confirm logged-out and missing-key attempts don't produce provider traffic. No database schema/data migration or ETF investment mutations.
5. Hosted testing, merge, deployment, ongoing licensing and phase 2 credential storage remain separate approvals.

Test script at change/etfService.test.js. Run node change/etfService.test.js from extracted ZIP for the offline handler and simulated DOM tests. Optional browser harness requires Playwright and Chromium; provide WA_PLATFORM_TEST_FILE and CHROMIUM_EXECUTABLE environment values. It serves temporary local files, stubs existing menu CSS/usage tracking and auth, so even a PASS is not actual WA visual or integrated security acceptance.
