# routes/etf.js — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `690e40ca1aab5234b3a2fc8f7df064eedf31d2521a3fadc25b7e2430c41fccf8`
Final SHA-256: `1c45e52892ded61fe6bcf96e4ed29612577c436eb6d29183c4754d63b7cdd270`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -1,6 +1,7 @@` | Replace direct axios dependency with node crypto and credential service imports; other imports unchanged. |
| `@@ -8,7 +9,13 @@` | Remove shared Polygon environment key; route provider calls through authenticated credential context; define bounded failure classifications. |
| `@@ -22,9 +29,48 @@` | Preserve 60-minute cache, add user invalidation/cleanup and relocate original sorting and movement formula into reusable rankComparison for fresh and cached responses. |
| `@@ -208,6 +254,7 @@` | Guard external symbol registration only; symbol list, edit and delete remain unchanged. |
| `@@ -229,8 +276,8 @@` | Replace Massive reference request with personal credential and encoded ticker, preserve symbol response validation and insertion. |
| `@@ -261,6 +308,7 @@` | Return controlled credential errors in existing symbol error path. |
| `@@ -384,7 +432,7 @@` | Guard comparison endpoint before processing or cache lookup. |
| `@@ -397,27 +445,7 @@` | Remove original underspecified user/category-only lookup; move lookup after symbol data selection and preserve sorting/movement in rankComparison. |
| `@@ -439,6 +467,13 @@` | Key cache by user, credential revision, category, requested rows, date and selected symbol/name/listDate fingerprint; preserve repeated sort reuse. |
| `@@ -466,8 +501,8 @@` | Use personal Tiingo credential via fixed endpoint and encoded query; leave price extraction intact. |
| `@@ -479,6 +514,8 @@` | Propagate explicit auth, quota and plan errors instead of silently caching incomplete data; ordinary provider outage retains existing missing-price behavior. |
| `@@ -489,7 +526,10 @@` | Wait for all parallel Tiingo requests before releasing credential buffers, then propagate failure or preserve original results. |
| `@@ -520,11 +560,13 @@` | Use personal Finnhub credential; propagate specific failures, retain normal outage fallback and avoid incomplete caching. |
| `@@ -580,32 +622,11 @@` | Use relocated original ranking/movement helper, keep temporary cache only for successful provider calculations, bound cache size. |
| `@@ -613,9 +634,10 @@` | Use same ranked response for fresh/cache; controlled credential failure. |
| `@@ -628,26 +650,20 @@` | Guard Finnhub quote, remove shared key configuration check, route through personal credential, preserve validated symbol and original quote response. |
| `@@ -655,7 +671,7 @@` | Guard Tiingo historical proxy. |
| `@@ -664,11 +680,12 @@` | Use personal Tiingo header, encoded symbol/date and controlled errors; original response body retained. |
| `@@ -676,23 +693,24 @@` | Guard Massive proxy, switch both adjusted/raw calls to personal credential, preserve calculation/result schema and controlled failures. |
| `@@ -873,7 +891,7 @@` | Guard inventory valuation; its SQL and calculations remain unchanged. |
| `@@ -912,11 +930,12 @@` | Use personal Finnhub and preserve ordinary outage fallback; explicit credential/quota/plan error stops request. |
| `@@ -927,8 +946,8 @@` | Use personal Tiingo and preserve seven-day fallback and last price extraction. |
| `@@ -937,6 +956,7 @@` | Propagate explicit credential/quota/plan failure from Tiingo fallback. |
| `@@ -967,10 +987,14 @@` | Settle parallel inventory calls before credential cleanup, preserve successful data response and controlled error. |
| `@@ -1265,3 +1289,4 @@` | Expose cache invalidation to credential router; default Express router export remains unchanged. |

## Structural comparison
- Named functions: 7 → 11. Removed/relocated: none. Added: credentialFailure, invalidateComparison, providerGet, rankComparison.
- Node syntax PASS. Removed/relocated functions and call sites are explained by hunk diagnosis; revised handlers exercised with controlled fixtures where applicable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
