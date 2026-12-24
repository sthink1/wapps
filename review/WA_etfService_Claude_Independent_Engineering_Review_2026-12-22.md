# Wonderful Apps: Independent Engineering Review of etfService

**Date:** December 22, 2026
**Reviewer:** Claude (Anthropic AI, model claude-sonnet-5-6), acting as independent security and implementation engineer. This review session did not prepare the changes.
**Candidate:** `etfService` at `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`
**Baseline:** `main` at `904fc714f6cdb87f566bd3be5e8324656d98175f` (candidate is 1 ahead, 0 behind)

## 1. Recommendation: FAIL / HOLD for production

The encryption, per-user isolation and route protections held up in the checks below. Two changes in `routes/etf.js` should not reach production as they are.

| ID | Severity | Release effect | Summary |
|---|---|---|---|
| F-01 | High | **Blocker** | A rejected provider key, with 5 overlapping requests, deadlocks the database pool and stops database work for all of WA |
| F-02 | High | **Blocker unless the owner accepts it in writing** | A 403 or 429 on one symbol now fails the whole Inventory report or comparison; `main` returned results |
| F-03 | Low | Fix with F-02 | Compare page shows "API error: 429" instead of the safe explanation |
| F-04 | Low | Deferrable | A saved key cannot be removed once its provider is deactivated |
| F-05 | Low | Release sequencing condition | Subscription page lists ETF under Premium before activation |
| F-06 | Info | Exclude recommended | Unrelated `.vscode/settings.json` change |
| F-07 | Low | Deferrable | Provider quota use: more refetching in some cases |
| O-01 | Owner attention | Not an etfService defect | The GitHub repository is public |

## 2. Findings

### F-01 (High, blocker): connection-pool deadlock
**Evidence (code).** `/compare`, `/activity/inventory` and `POST /symbol` call providers inside `withTransaction` (`routes/etf.js` lines 451, 931, 267), which holds one pool connection. When a provider definitively rejects a key, `request()` awaits `markRejected()` (`services/etfCredentials.js` lines 213-218, 232, 239), which needs a **second** connection from the same pool. `dbConnection.js` limits hosted pools to 5 or fewer, with `waitForConnections: true` and `queueLimit: 0`, so waiters never time out.

**Evidence (executed).** Pool limit 5, synthetic user, provider stub returning 401:
- 4 concurrent `/compare`: all returned 422 (expected).
- 5 concurrent `/compare` (Tiingo 401): **all hung** (no response in 8 s). A different user's database-only request then hung, and so did a plain `SELECT 1` on the pool.
- 5 concurrent `/activity/inventory` (Finnhub 401): all hung.
- `main` under 5 concurrent `/compare` with Tiingo 401: all returned 200.
- The `/compare` result was the same on Node 18.20.5, 22 and 24.22.1.
- `POST /symbol` has the same pattern (code inspection only).

**Impact.** Login checks and every other feature use this pool. Recovery needs a process restart. The status update never runs, so the key stays `VERIFIED` and the hang can recur. A key that expired or was revoked at the provider, plus a few tabs or repeated clicks, is enough; a user could also do it deliberately. A lower `DB_CONNECTION_LIMIT` lowers the threshold. The value set on Render was not inspected.

**Recommended correction.** Never acquire a second pool connection while holding one. For example, record the rejection in the request context and run `markRejected()` after the route's transaction has released its connection. Moving provider calls outside transactions is a larger alternative.

**Retest.** With pool limits 1 and 5, send 20 concurrent requests to each of the three routes with a 401 stub. All must complete, the credential must become `REAUTH_REQUIRED`, and a following unrelated query must succeed.

### F-02 (High): loss of partial results and fallback
**Evidence.** `credentialFailure()` includes `PROVIDER_LIMIT` and `PROVIDER_PLAN`, and `routes/etf.js` rethrows these per symbol (lines 517, 568, 972, 993). Executed with two held symbols and Finnhub failing for one only:

| Finnhub result | `main` Inventory / Compare | Candidate Inventory / Compare |
|---|---|---|
| 403 | 200 / 200, both symbols (Tiingo fallback for price) | 424 / 424, nothing |
| 429 | 200 / 200, both symbols | 429 / 429, nothing |
| 500 | not run | 200 / 200, both symbols |

**Impact.** One symbol outside a user's provider plan, or a per-minute limit on a longer list, removes the whole report. With personal free-tier keys this may be more likely than before. Real provider behavior was not tested. The developer's `routes__etf.js_verification.md` records the stop as intentional, but the review brief does not list this as an approved behavior change (Standard CS-01, B.1 level 3).

**Recommended correction.** For 403 and 429 on a single symbol, keep the `main` fallback, do not cache the incomplete result, and tell the user it is incomplete. Keep the full stop for a rejected key.

**Retest.** Repeat the table above; candidate results should match `main` apart from the added notice.

### F-03 (Low): safe message lost on Compare page
`httpdocs/etfCompare.html` `fetchWithAuth` throws `'API error: ' + status`, so 409, 422, 424, 429 and 503 show as a number. Show the response's `message`. Retest by stubbing each status. (Code inspection.)

### F-04 (Low): no removal after deactivation
`manage()` looks up only active providers. Executed: with a provider set `IsActive=0`, `remove` returned 400 and the encrypted row remained. Allow removal of the user's own row for inactive providers. Latent today. Retest the same fixture.

### F-05 (Low): activation window
`subscription.html` lists ETF Investing under Premium, while the unchanged production `AppT` row requires plan 4 until activation. If production `DevelopmentMode` is 1, `DevelopmentAvailable=0` also blocks non-administrators (`services/subscriptionService.js` line 179). Plan activation promptly after the deployment is verified, or accept the temporary mismatch.

### F-06 (Info): editor setting
The candidate adds `python.terminal.useEnvFile: true`. It is unrelated, and it would load `.env` values into VS Code Python terminals. Recommend excluding it through a separately authorized step.

### F-07 (Low): quota
The cache key now includes `rows`, so changing the row count refetches (executed: 4 new calls). Any failed symbol prevents caching, so each reload refetches all symbols. `/compare` has no per-user request limit. Each user spends only their own quota.

### O-01: public repository
The GitHub API reports `sthink1/wapps` as public. It tracks `review/` and `README.md`, which describe unresolved One Tree security findings on a live system. Consider making the repository private, after checking effects on Render's connection. No tracked `.env`, key or dump files were matched by filename. Git history was not scanned for secrets.

## 3. Checks and results

| Check | Method | Result |
|---|---|---|
| Encryption: round trip; other user; other provider; altered ciphertext or tag; 4-byte tag; wrong key | Executed | Round trip succeeded; all six misuse cases rejected |
| Nonce uniqueness, 2,000 encryptions | Executed | 2,000 distinct |
| Service routes: no user; native client | Executed | 401, 401 |
| Missing or foreign Origin | Executed | 403, 403 |
| Key with a space; extra `userId` field; unknown action; unknown provider | Executed | 400 for all |
| Saved key echoed by save or status | Executed | Not echoed |
| Per-user action limit | Executed | Sixth call in a minute: 429 |
| Unsupported required provider | Executed | Not ready; `ETF_SERVICES_REQUIRED` |
| `inventory-symbols`: forged `userId`, sold-out symbol, provider calls | Executed | Own held symbol only; 0 calls |
| Comparison cache: re-sort; second user; new credential | Executed | Re-sort 0 calls; second user and new credential each refetched |
| Provider origins fixed, redirects refused, no shared-key fallback in the ETF routes | Inspection | Satisfied |
| AES-256-GCM, versioned key, AAD binds user, provider and version; stale rejection cannot overwrite a new key | Inspection | Satisfied |
| Service worker does not cache authenticated or API requests | Inspection | Satisfied |
| Entitlement gate ahead of both ETF routers | Inspection | Present; not executed |

**Fixture.** Scratch copy of the candidate; local MariaDB 10.11.14 with minimal synthetic tables and the candidate's test SQL; `routes/etf.js`, `routes/etfService.js` and `services/etfCredentials.js` as committed. Authentication, logger and database module were stubbed (pool options mirrored). Provider calls were stubbed; no external provider was contacted. `requireAppAccess` and `usageActivity` were not mounted.

**Previously accepted evidence** (Phase 1, Phase 2, inventory-symbols correction, D06, D07-A, ST-01 to ST-03) is preserved and was not repeated. It does not cover F-01 or F-02 as far as the brief describes it.

## 4. Provenance and Standard #1 (B.1) disposition

| File | Baseline SHA-256 | Candidate SHA-256 (GitHub bytes) | Manifest match |
|---|---|---|---|
| `server.js` | `801f35c8baea6f02bfc5bfe671fbaf79a4627f6b5cb10383dff40bcbd6ba8db1` | `631005a90e05c98303913b12b58b8803e97ff1d137d6a103d28e124a10d26ae6` | CRLF form |
| `routes/etf.js` | `40f93b922e06ff3f8adc528dfe6c40abc6ef9fa97136a7acdc8cd4687fc86264` | `b704279936f6283708ca66bd1d6ec584e5edc79002b34e4afabe3829409a2c7f` | CRLF form |
| `routes/etfService.js` | `NEW (no original)` | `3239c7d197faf0089940439f3421a82afadd3ec910fe0fa03c1005825dd5294f` | as committed (LF) |
| `services/etfCredentials.js` | `NEW (no original)` | `030201426a02bd6a0c86f784eb580c9e6024878478a26d7199478095c4f21d9d` | as committed (LF) |
| `httpdocs/etf.html` | `8d25832e97f89917680905c39d2aeffc3aa93db07d320cf17a9d4073e5fa6b52` | `4e683c46585cd5cc4c868fdff95bbf113c728b541033a2d0d207407094ac2192` | CRLF form |
| `httpdocs/etfCompare.html` | `a43ced0789377d87cc45df75b60fcc64e5f61c7118d75293c33bdeef0f45e8ea` | `993405908cf8107b78663c5905072b3ebd450f4e2044aac4a8f9c81aac5a492f` | CRLF, no final newline |
| `httpdocs/etfService.html` | `NEW (no original)` | `ccb9ffe24c9dd58f889c6a8ff0b0e6ebb39e2f3dd01a363ed18d9835db046962` | as committed (LF) |
| `httpdocs/home.html` | `c49a830a6cf23eb7d5dc010013a9d17843fdfc9c46b77d9cd688da852d8ceae5` | `aaadcc712949ac0b609d9fa404765908e135b10b21f2f97b8f5c6ca28df54b67` | CRLF form |
| `httpdocs/subscription.html` | `f06e51b574cfcd3267e77bdc95c5bdb248099ce0cc398e7873f72888cf1f6a59` | `d465f46883adb8d36386f613b0445bdbe5c6a5c1fa0f23b0a88c406659cf1f8b` | CRLF form |
| `httpdocs/js/etfAccess.js` | `NEW (no original)` | `4931f83baa5a24b84f5ce5dc631e54ae9dd2ed6e71daf67f02b21089feb51eba` | as committed (LF) |
| `httpdocs/js/etfService.js` | `NEW (no original)` | `8608d73e31f9f97490c9b2ccbe23e877bb9b8cd818dab23f810260ac69c7216f` | as committed (LF) |
| `sql/etfServicePhase2_test.sql` | `NEW (no original)` | `3b5cf6395b8485aa321d55b638ac205c862eff036a6fda5a51dbe755f4c1016b` | as committed (LF) |
| `install/INSTALL.md` | `f68f49cb20dce4fdf655dfa29dc8d6381b39f9c1b612ec1b0e93d903bc3bbca2` | `c1659ad4fa07847cce3238e33c1b319c29c1aaaa8e0a04de40cbfb98167c7310` | as committed (LF) |
| `.vscode/settings.json` | `d35162c47a80b0aa3ae9f1f5d387f1aebdb794f21746fce95ec3e48c9de10d1f` | `57d0ad307bf4a6ce9cdb7431d8660c62cbeb4b0dc434cd4769e74604e8d83fb3` | no manifest entry found |

The manifest match column shows the line-ending form whose hash appears in the change records; differences from GitHub bytes are line endings only. All 12 operational files in the brief also have the expected byte size in Drive (LF or CRLF form). Drive contents were not hashed.

| B.1 level | Disposition |
|---|---|
| 1. Source comparison | `server.js` and `routes/etf.js` diffs examined; new service and router files read. UI diffs sampled. Byte-for-byte reverse reconstruction not performed |
| 2. Structural | No route, HTML id, function, inline handler or script reference removed in the four revised pages or ETF router; `inventory-symbols` route added. CSS not fully inventoried |
| 3. Functional impact | **Not satisfied:** F-01, F-02 |
| 4. Independent testing | Bounded offline tests above |
| 5. Final deliverable | Candidate identity and hashes verified |

**Standards consulted:** production root `README.md`; File Development and Delivery Process v1.2; Core Standards v1.0 (mainly CS-01, 05, 06, 09, 11); Detailed Standards v0.4.1 and Decision Register, searched for relevant clauses only. `CLAUDE.md` and `TechSummary.md` were not re-read.

**Discrepancy:** README section 4 still names `reviseMore` as the active branch; the brief and GitHub show `etfService`.

## 5. Coverage gaps

- The production schema and entitlement scripts and `WA_etfService_Production_Migration_2026-12-22.zip` were not found in the Drive search or the GitHub candidate. Their contents and hashes are **not reviewed**.
- The selective investment-record migration was not reviewed. It needs its own review, live preflight and owner approval.
- Database dumps were not opened. Production post-checks are owner evidence.
- No browser, visual, Render or live database testing. Developer test scripts were not re-run.
- `etfService.html` was not reviewed line by line or rendered; `INSTALL.md` was only searched.

## 6. Release readiness and rollback

The additive two-table design allows a non-destructive rollback, and no whole-database replacement is needed. Order matters:

1. Deploy code first; activate entitlement only after the deployment is verified.
2. To roll back after activation, **restore the `AppT` row first, then redeploy `main`**. The `main` code uses shared provider keys, so leaving Premium activation in place would open shared-key ETF features to Premium users.
3. Keep the shared provider environment keys until the rollback window closes.
4. Keep the new tables and the separate production encryption key; take a verified backup before any data change.

**Before release:** correct F-01; correct or explicitly accept F-02; run the targeted retests; supply the migration package for review. Corrections follow the A to D process. A later PASS would still not authorize deployment.

## 7. Restrictions observed

No source file, existing document, GitHub content, branch, hosted database or Render service was changed; no merge or deployment was started. The only write to Drive is this report, in `WonderfulAppsRender/review/`. The repository was cloned read-only; test copies and the test database existed only in the reviewer's scratch environment.
