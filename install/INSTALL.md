# WA etfService — Inventory reconciliation (Option A), December 25, 2026

**Step B — owner manual installation only.** Scope approved December 25. Target C:\AppProjectwDB\WonderfulAppsRender, existing etfService branch at last reported HEAD a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40 with installed FR-01/FR-02 overlay. Do not reset that overlay, change branches, install in production, commit, push, merge or deploy under this package.

## Scope

Only the Inventory Report in httpdocs/etfActivity.html changes. A category displays full inventory cost and calculated value/change/percentage only when all of its holdings have valid valuations. Grand value/change/percentage require complete valuations across all categories. Other fully priced categories and individual rows remain visible. Missing values remain N/A; no price imputation. Calculated dollar change is derived from value minus cost at the precision of the displayed cents, and percentage from these same amounts (N/A if displayed cost is zero). Raw inventory cost and value aggregations are preserved. The message distinguishes possible unavailable-price causes; no definitive delisting or provider-limit diagnosis is inferred. Color for unavailable aggregate performance is neutral.

Prior FR-01/FR-02, FC-01 and FC-02, all earlier test/review findings, SQL and rollback rehearsals remain preserved at their tested versions. Only the superseded partial-subtotal policy of CD-04-INV-01 is replaced by the owner-approved Option A. No DB, credential, provider, route, cache, config, historical records or other operational file changes. The prior independent reviews remain evidence; reconcile FC-03 with this narrow new correction before FC-04. No release gate is bypassed.

## Manifest and Step C

| Action | WA-relative path | Exact original SHA-256 | Final SHA-256 |
|---|---|---|---|
| REPLACE | httpdocs/etfActivity.html | c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094 | ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5 |
| REPLACE | install/INSTALL.md | b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8 | See FINAL_SHA256SUMS.txt |
| NEW | change/WA_etfService_Inventory_Reconciliation_2026-12-25/ | N/A | See PACKAGE_SHA256SUMS.txt |

1. Stop local Node. Confirm existing etfService worktree and last reported HEAD; do not discard any owner modifications or independent reports. Check both exact original hashes using Get-FileHash -Algorithm SHA256. If baseline differs, stop and reconcile.
2. Unzip separately. Verify extracted files against FINAL_SHA256SUMS.txt and all manifest-listed members against PACKAGE_SHA256SUMS.txt. Keep exact original backups outside public web root and Git staging.
3. Manually replace only the two listed existing files at their WA-relative paths and add the new evidence directory. Recheck installed final hashes. Synchronize only the active WonderfulAppsRender worktree to its matching Google Drive.
4. Start local Node as usual; confirm local mode and wapps_test_v2 identity. Use only existing test accounts. No SQL, transaction, key, provider, environment, branch or production change is required.

## Step D — targeted Inventory acceptance

- INV-A: Using an existing test user with fully priced holdings, load Inventory once; check all numerical category totals and grand total reconcile (value minus cost equals change, percentage = change / cost × 100). If displayed cost is zero, percentage is N/A. Do not generate new trades.
- INV-B: With an existing mixed-price test inventory (e.g. sthink's previously observed unavailable holding), verify full category inventory cost, individual available values, individual N/A, affected category and grand Value/Inc-Dec/% all N/A, unaffected fully priced categories still show numerical totals, and neutral explanatory message. Do not add/sell securities, deliberately exhaust provider limits or repeatedly reload in order to create missing prices. Fully unpriced and malformed-price cases have been covered in offline fixtures; only repeat with real data if naturally available.
- INV-C: Print preview from the loaded report (no extra market-data load) and verify same totals, unavailable values and explanatory message. Close preview without printing if desired. Confirm normal controls remain visible and no unintended appearance changes. Offline print-control invocation and exact CSS equality passed; real Chromium executable unavailable in preparation environment.
- Preserve FC-01/FC-02 and all unrelated acceptance. Supplement the independent review with the final changed file and evidence; then proceed with owner-approved commit/staging verification only. No production merge, database/entitlement activation or deployment authorization.

## Rollback

Stop local Node; restore only the two exact backed-up versions and verify original SHA-256 values. Synchronize the development worktree. Retain evidence; do not roll back other installed FR corrections or alter data, branch or production. The preceding December 24 partial-valuation behavior will return if the original HTML is restored.

## Historical installation instructions — retained byte-for-byte, not active instructions

# WA etfService — Final FR-01 and FR-02 correction (December 25, 2026)

**Step B candidate — owner manual installation only.** Target `C:\AppProjectwDB\WonderfulAppsRender`, existing `etfService` branch at `a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40`. Active authority: Google Drive WonderfulAppsRender. No new branch, production/main installation, database schema, isolation, SQL, provider, environment or key change; no commit, push, merge or deployment authorized by this package.

## Scope and installation manifest

FR-01 opts only the ETF sale transaction into the existing, unchanged, bounded snapshot retry helper. FR-02 invalidates the Compare page on a detected token/logout mismatch, server 401, or page departure; clears both rendered and retained data, selection, inventory highlighting, and modals; guards asynchronous continuations and output actions. Normal valid-session behavior and cache policy are retained. Reopen the page after invalidation; do not adopt a new token in the invalidated document. All previously accepted tests and independent SQL rehearsals are preserved.

| REPLACE exact path | Original SHA-256 | Delivered SHA-256 |
|---|---|---|
| routes/etf.js | ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688 | 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1 |
| httpdocs/etfCompare.html | 987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94 | a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084 |
| install/INSTALL.md | 93fbc2837bfa9b4bebd0de0c380ef49175f82f93c028ecac510001b0e3ab10da | See FINAL_SHA256SUMS.txt |

NEW evidence: `change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/`. Retain prior evidence. The owner's December 24 public-repository decision remains recorded; nothing here authorizes publishing additional secrets, dumps, backup files or new reports.

## Step C — manual installation only

1. Stop the local test server and confirm `git status --short --branch` and `git rev-parse HEAD` in WonderfulAppsRender; expected HEAD is a47f4ea. Do not discard untracked independent reports or unrelated owner edits.
2. Extract the ZIP separately, verify the three original SHA-256 values and extracted final hashes in `change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/FINAL_SHA256SUMS.txt`. If any baseline differs, stop for reconciliation. Keep exact owner-controlled _COPY backups outside Git staging and the public web root.
3. Replace only the three listed files at their actual project-relative paths, and retain the new evidence directory. Verify installed final hashes. Synchronize only WonderfulAppsRender to its matching authoritative Google Drive folder.
4. Start local Node as usual using the existing local environment; confirm wapps_test_v2 identity. Never use a production DB or production key for these checks. No SQL or environment change is required.

## Step D — focused acceptance (not yet performed on live WA)

- FC-01: have the independent reviewers or owner run the actual concurrent sale and purchase cases on an isolated, disposable MariaDB fixture with snapshot isolation ON, pool limits 1 and 5, using synthetic holdings (never actual investment transactions). Include four different-symbol sales x5 (20 successes expected), two different-symbol sales x20 (40 successes), mixed sale/purchase x5, same-symbol oversale refusal, unique transaction sequence, failure rollback and no replay after uncertain commit. Check final holdings and committed counts, dispose fixture. Do not configure production isolation; note actual MariaDB version. If a disposable DB is unavailable, report as pending and seek separate test-only owner approval for a carefully scoped hosted-test fixture; do not modify existing records or blindly retry a failure. The included Node model passed but does not replace engine-level testing.
- FC-02: local browser sign in as test user, load one Compare category, check displayed rows, highlighting, 5 -> 25 -> 5 -> 25 cache behavior, Invest/Prompt and print with existing permissible provider calls. Use same-tab session invalidation test in a local test tab only (for example set the explicit logout flag through DevTools, then click Load; do not print or paste the access token). Confirm both tables empty, no previous categories, Invest disabled, modals and retained state cleared, no additional Compare request; then sign in/reopen through normal WA UI. For cross-tab test use two local test tabs, logout or change test user in the other and confirm Compare reloads empty with no old display. The isolated delayed-response tests cover category, comparison and inventory success/error including JSON parsing; exercise a real delayed response only where feasible without unnecessary provider activity. Do not deliberately exhaust provider quota.
- FC-03 review just FR-01/FR-02 and exact revised files, not the complete prior review. FC-04 after owner-approved commit/push, verify exact corrected Live staging commit, database identity and targeted functionality. FC-05 consolidate acceptance. Production merge, optional eg import and entitlement activation remain separate owner decisions; preserve all accepted prior results.
- Residual: this page handles detected session invalidation, not active polling or a general authentication overhaul. Already-exported/printed/copied data cannot be withdrawn. A page with no further focus, data/action, storage or lifecycle event is not claimed to detect same-tab storage mutation instantly.

## Rollback

Stop local Node, restore all three exact owner backups, validate original SHA-256 values, synchronize only the development worktree. Retain historical evidence. No database migration or automatic removal of committed test records. Do not restore an entire database or modify production.

## Historical installation instructions — retained byte-for-byte, not active instructions

# WA etfService — CD-04-INV-01 Inventory totals correction (December 24, 2026)

**Step B candidate only.** Owner approved focused Step A. Install in `C:\AppProjectwDB\WonderfulAppsRender` on existing `etfService` branch (fc3b2ce plus installed subsequent corrections). Do not install in Production, change branch, reset prior revisions, merge or deploy.

## Scope and installation manifest

Only the Inventory Report's calculation and explanatory message change. No backend, DB, provider, credentials, cache, purchases/sales, navigation, PWA or unrelated UI changes.

| Path | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| httpdocs/etfActivity.html | REPLACE | d2226dc1b4d5ff23caf338b936a6b4179867d1c8a19262bae4a0616525a755a6 | c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094 |
| install/INSTALL.md | REPLACE documentation | bf989effb2e3c0487bd5e0bf0d8fdbfeb2ca74ede4eb2583234a7640cae1d45e | See FINAL_SHA256SUMS.txt |

New private evidence: `change/WA_etfService_CD04_INV01_Inventory_Totals_Correction_2026-12-24/`. Retain all previous evidence. Do not stage detailed review/security evidence in public Git.

## Step C — manual installation only

1. Stop the local server. Confirm existing etfService worktree with `git status --short --branch`. No reset/checkout.
2. Extract ZIP separately. Check original file hashes against the table (`Get-FileHash -Algorithm SHA256`); if any differ, pause for reconciliation. Retain exact _COPY backups outside Git staging.
3. Manually replace the two listed files at their exact paths, retain the evidence directory privately, and verify final file hashes against `change/WA_etfService_CD04_INV01_Inventory_Totals_Correction_2026-12-24/FINAL_SHA256SUMS.txt`.
4. Synchronize only WonderfulAppsRender to its corresponding authoritative Google Drive folder. Start local Node as usual with verified test DB identity wapps_test_v2. No SQL, .env, provider or credential changes.

## Step D — targeted acceptance

Sign in as sthink, select Inventory once; use existing records and normal provider allowances. If KCAI or another holding has no price, its own current price, total value and changes remain N/A. Inventory Cost remains the sum of all holdings. Category Subtotal and Grand Total sum available market values and gains/losses; percentage uses the cost basis of the priced holdings only. If all holdings in a category are unpriced, its market value and performance remain N/A. If all holdings in the complete report are unpriced, grand value/performance remain N/A. An explanatory note appears when price data is omitted from the totals; prior partial-result warning is preserved. Print preview should display the note and both totals legibly using existing print design. Do not intentionally exhaust limits or change/remove holdings to create unavailable prices. Compare current report arithmetic based on actual returned prices, not historical fixed market values. Record actual observations. The previously attached report provides an illustrative example only.

CD-01, CD-02, CD-03 (including 14-record cleanup), Phase 1/2, UI, comparison, prior staging and independent simulated failure tests retained. CD-04-A accepted; CD-04-B generated correct holdings/N/A but identified this subtotal defect. Await targeted CD-04-INV-01 live acceptance and then CD-05 cache, CD-06 inactive-provider security, CD-07 consolidated reporting and reviewer closure. Do not repeat unrelated accepted tests.

## Rollback

Stop local server, restore the exact two backups, verify original SHA-256 hashes, synchronize only the development worktree. No DB rollback or record changes are needed for this frontend correction.

## Historical instructions (retained verbatim for evidence; not current installation steps)

# WA etfService — CD-03 snapshot conflict correction (December 24, 2026)

**Step B candidate only.** Install in `C:\AppProjectwDB\WonderfulAppsRender`, existing `etfService` branch, baseline commit `fc3b2ce` plus the installed December 23 correction. Do not install in Production or reset the branch. The source authority is WonderfulAppsRender on Google Drive.

## Scope and installation manifest

Replace only the three source files below and this installation instruction file. No schema, SQL script, environment variable, database isolation, external provider, or production change.

| Path | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| utils.js | REPLACE | 67d80f9b52774a9f4513fde0673efc2d7a0918c577c273aef910f91f9ad169a8 | cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556 |
| routes/weights.js | REPLACE | e9e261eed8b60bedefb3f5efd6b7443c91de51f35abb3ab5681671582ad64582 | f1d60708292e0e796f3795b4322b6b86a71d9a97db0f7afd1bf5dcc95a9b137a |
| routes/activities.js | REPLACE | d518f9a3083c9094dece90562a7575b7c49234c97fba84afacd1869a27fc5f7d | b16bd969fdb238229fb7b6de972fdc2da0cf6663803d4145c50383b91e5691fa |
| install/INSTALL.md | REPLACE (documentation) | 8aab7b466b234e70eea10f203074266ea407c19f1455219fd4c885fef5b06dfc | See FINAL_SHA256SUMS.txt |

New evidence directory: `change/WA_etfService_CD03_Snapshot_Retry_Correction_2026-12-24/`. Keep private; do not stage sensitive review evidence in the public Git repository.

## Step C — manual installation

1. Log out of the test browser; stop the local Node process (Ctrl+C) including any diagnostic process. In the existing PowerShell worktree, use `git status --short --branch` to confirm etfService. Do not discard the previously installed correction.
2. Extract the ZIP in a separate folder. Use `Get-FileHash -Algorithm SHA256` to check each existing original against this table and each extracted file against `change/WA_etfService_CD03_Snapshot_Retry_Correction_2026-12-24/FINAL_SHA256SUMS.txt`. If any originals differ, pause for reconciliation; do not overwrite unrelated edits. Keep owner-controlled _COPY backups of all four originals outside Git staging.
3. Copy the four listed paths to the same paths in WonderfulAppsRender. Keep the new evidence folder privately and retain earlier evidence.
4. Verify installed hashes, synchronize WonderfulAppsRender with its corresponding GD folder. No .env or SQL changes. Start local Node with the usual local settings, verified test DB wapps_test_v2, and ordinary logging; if a temporary diagnostic flag was set earlier, remove only that temporary flag. Never expose secrets or enable diagnostics on Render production.

## Step D — targeted acceptance (not yet executed)

Preserve accepted CD-01 (both pool limits), CD-02, earlier ETF and staging tests. Retest only CD-03 and relevant regression paths with the existing test user and test database. Before re-running, use a **new unused weight date** and fresh activity/budget test tag, avoiding all earlier partial records. Do not delete unrelated records. Confirm all five concurrent creations, unique IDs, correct relations, individual readback and successful full weight update with activities. Report unexpected HTTP 500 or exhausted retries, do not blindly resubmit. Clean up only individually identified test records after verification, including previous CD-03 attempts, retaining accepted test evidence. CD-04 onward and any required reviewer closure remain outstanding; do not merge or release.

## Rollback

Stop local Node; restore the four exact backups and verify original SHA-256 hashes; synchronize the restored development files only. Restore the historical installation instructions. The retry correction performs no migration; a code rollback does not delete records written by a successful request. Reconcile test records separately under the existing test-only cleanup procedure. Never restore a database dump over production.

## Historical instructions (retained verbatim for evidence; not current installation steps)

# WA etfService — Post-independent-review correction, December 23, 2026

**Step B candidate only.** Target: `C:\AppProjectwDB\WonderfulAppsRender` on existing `etfService`, original tested commit `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`. No production installation, database execution, commit, merge, deployment, new branch or key change is authorized.

The owner approved the consolidated Step A including limited Weights, Activities and Budget changes. Preserve Phase 1/2, D01–D07, UI, inventory-symbol and staging ST-01–ST-03 acceptance. This package requires targeted Step D regression tests, actual database-engine concurrency/rollback rehearsal and independent reviewer closure before release.

## Manifest
Copy only these exact paths after confirming current baseline. Retain owner-created _COPY backups outside Git staging. A private copy of the new change evidence should be kept outside public Git; do not commit review reports or detailed security evidence.

| File | Drive original SHA-256 | Candidate SHA-256 |
|---|---|---|
| dbConnection.js | a08207d21ffe6a1723c82329c9adb36dbf8ee158f34b603058b6cb7ffad7e717 | 461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60 |
| routes/etf.js | 6064abd5d0679ad90ba1d70cebbf9563d265268c2c87eed8f1813cc77a565200 | ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688 |
| routes/weights.js | d7c58d6d549f236340b3e68ba868af4982f761d5f5cc23d356ee8eaef33f9d49 | e9e261eed8b60bedefb3f5efd6b7443c91de51f35abb3ab5681671582ad64582 |
| routes/activities.js | 202625f04cb726171caf4a0997caf48fdaac24fc2ff8f66a15ec3e7023905895 | d518f9a3083c9094dece90562a7575b7c49234c97fba84afacd1869a27fc5f7d |
| routes/budget.js | fe09d89b0c6b512849533358821b96c88cc6f9406a22025f6d09a02b716508c8 | ef62e84b09750207112ab580949e5d76ddfd4fb3ad844c69279c2acceaf5cdaf |
| services/etfCredentials.js | 030201426a02bd6a0c86f784eb580c9e6024878478a26d7199478095c4f21d9d | ef785e0ed5a6ad5e9cdbad801cc305efb3a4336775a8c9e80a6e9039044f1217 |
| httpdocs/js/etfService.js | 8608d73e31f9f97490c9b2ccbe23e877bb9b8cd818dab23f810260ac69c7216f | bc6e66cc10596e72ced82bebfff23b5d8e1989eef33a80ee60befcf79bbdbf46 |
| httpdocs/etfCompare.html | 47f3181e31f5ea2f50fb709c2a2eba442595a0aa64e991c7982b9c5802a6074e | 987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94 |
| httpdocs/etfActivity.html | c234bea1fb3637727fd45b06110371b48c515909ccc56deda478ffc0e958403b | d2226dc1b4d5ff23caf338b936a6b4179867d1c8a19262bae4a0616525a755a6 |
| .vscode/settings.json | f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec | f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec |
| README.md | 1a04fb903d96c9efecc30acb27153da4b7ccd82003ef14299aae1954a9150b8a | 0f02d85c47395b7f5856fde1c691dbb6856068f1e4525bc82626def5f71a6b5e |
| CLAUDE.md | 7cc26448ee9d68b4278d79a002392caf633ea43feb5b2026fcbdb8f860ef17b5 | f83ef9b3f96abcfa08450d3224dca1f5312177bae06b7796dba0143d9f81c6fd |
| TechSummary.md | d98c5ad74b0a6f134fd93ad75e65a98d8288b0c130afcd66c2b15dad8d2a58c7 | e104b945636302e74490adf242f44b54e0107141ce6a99a917b472344ac602aa |
| install/INSTALL.md | c1659ad4fa07847cce3238e33c1b319c29c1aaaa8e0a04de40cbfb98167c7310 | See SHA256SUMS.txt |

Editor settings: authoritative Drive already matches the approved restored main content (line-ending normalization); Git fc3b2ce contains the unrelated Python setting. If local editor file is either the exact Drive original or the exact Git original recorded in the separate config report, use delivered Drive bytes. Otherwise stop and reconcile.

## Installation
1. Stop local Node. Confirm branch etfService and baseline fc3b2ce; check `git status --short --branch`. Do not use checkout/reset commands to discard unrelated changes.
2. Extract into a separate temporary folder, not directly over the project. Compare originals with the manifest (CRLF conversion can cause mismatch; resolve any unexpected content before proceeding).
3. Manually copy the listed files to matching project-relative paths. Keep the new evidence folder in a private review location (or in the project change folder excluded from public Git); retain all previous change folders. Never stage either private SQL or raw review evidence in public GitHub.
4. Verify the files with Get-FileHash -Algorithm SHA256 against the provided checksum list; synchronize only the matching WonderfulAppsRender Drive folder. Start local Node only with WA_ENV=local and identity wapps_test_v2. Do not re-run schema migration or replace .env. Report installation, then proceed with bounded Step D. No database scripts in this application ZIP.

## Rollback
Stop local Node; restore the 14 owner-backed-up originals (editor settings from pre-install local backup if different), compare hashes, synchronize the restored development files. Do not remove accepted prior ETF changes, provider tables, saved keys, branch, or accepted documentation. No production changes. Private SQL package has separate guarded rollback and is not authorized to execute.

## Step D scope
Actual MySQL/MariaDB: synthetic concurrent pool limits 1 and 5, first and existing sequence allocation, rollback on failing writes/commit, same-symbol simultaneous sales, concurrent weights/activity and recurrence creation; compare/inventory provider failures, no DB lease held across external calls, delayed rejection isolation, quota fallback and incomplete display/no cache, page cache 5 to 25 to 5 to 25 and account changes, inactive provider removal. Run with test data or isolated clone, never production. Test authentic browser layout and all touched mutation paths; no need to repeat unrelated completed WA tests. Independent reviewer should inspect final exact files and rehearse private SQL in a disposable MariaDB clone before production authorization.

---

## Historical install instructions (do not execute)
# WA etfService — Inventory-symbols correction installation and rollback
**December 22, 2026 — Step B delivery for manual Step C**
Target only C:\AppProjectwDB\WonderfulAppsRender, branch etfService, base 904fc714f6cdb87f566bd3be5e8324656d98175f with installed, uncommitted Phase 1, Phase 2 and UI correction. Google Drive WonderfulAppsRender remains active authority. No production/main, database migration, new encryption key, provider account, branch or deployment action is authorized.

## Scope and accepted results
Owner approved the database-only inventory-symbols endpoint and narrow Compare request substitution. Existing D01–D05, UI-03, D06-A/B, credential-readiness and retired configuration checks are accepted; live lower-membership test deferred by owner (dump: all 17 users Platinum or Diamond). D07-A all five passed, including ComparisonRequests: 1. Preserve these results and prior evidence. D07-B server cache independent fixture result preserved; no claim of live provider-call counting. The new correction eliminates market-price retrieval for highlighting; the full Inventory page is unchanged. No schema changes.

| Replace exact path | Original SHA-256 | Final SHA-256 |
|---|---|---|
| routes/etf.js | 1c45e52892ded61fe6bcf96e4ed29612577c436eb6d29183c4754d63b7cdd270 | 6064abd5d0679ad90ba1d70cebbf9563d265268c2c87eed8f1813cc77a565200 |
| httpdocs/etfCompare.html | 76c1ad19ac017470f1e29a60e57686f9ff714716bc9b977a0a5fcf0cca48e01d | 47f3181e31f5ea2f50fb709c2a2eba442595a0aa64e991c7982b9c5802a6074e |
| install/INSTALL.md | e53949a9cd10779406c35752c5b6eb9b18f381727f691946632562d1452f1d5d | See SHA256SUMS.txt |

## Step C
1. Stop local Node. Confirm branch etfService and verify original hashes. If any mismatch, stop and reconcile; never overwrite unrelated owner edits. Back up the three originals outside the worktree/public webroot in owner-controlled _COPY copies.
2. Extract separately and copy only the listed three files and the new change/WA_etfService_Inventory_Symbols_Correction_2026-12-22/ evidence directory to matching WA-relative paths. Do not remove prior evidence.
3. Verify exact installed files from the development root:
   ```powershell
   Get-Content .\change\WA_etfService_Inventory_Symbols_Correction_2026-12-22\SHA256SUMS.txt | ForEach-Object {
       if ($_ -match '^([0-9a-f]{64})  (.+)$') {
           $expected=$Matches[1]; $file=$Matches[2]
           if (!(Test-Path -LiteralPath $file)) { throw "Missing: $file" }
           if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower() -ne $expected) { throw "Mismatch: $file" }
       }
   }
   ```
4. Synchronize the active development Google Drive copy. Restart the local Node server in the existing local mode; verify wapps_test_v2. No migration, no .env changes, no secrets in chat, project backups or Git.

## Targeted Step D
- IS-D1 (database-only access, zero provider request route): while signed in as an entitled user, use authenticated GET /etf/activity/inventory-symbols (no-store); expect HTTP 200, response data array with symbol only. Compare symbols with known holdings privately. Use charter (entitled without credentials) to confirm the same endpoint returns 200, even with no verified provider keys; do not establish additional accounts. If no holdings, expect empty array. Use separate users to confirm ownership; report only status/count, not keys or holdings. An unauthenticated request must return 401. Lower-membership live test remains deferred.
- IS-D2 (browser regression): as sthink, open Compare, select a category with few symbols and Rows 5. If provider allowance is currently exhausted, do not force a new comparison; defer the first comparison until quota is available. In Developer Tools Network, on initial Load expect /etf/compare and /etf/activity/inventory-symbols (200), **not /etf/activity/inventory**. Both tables should highlight existing held symbols yellow. Repeat Load without changing category: expect one comparison request total and another database-only symbols request, no full inventory request. Change Sort By/Order and confirm correct highlighting and no further comparison request. The independently tested full Inventory handler is unchanged; no need to repeat quota-consuming full inventory tests unless a specific regression appears.
- IS-D3: report any discrepancy. No deliberate quota exhaustion. Only separately authorized commit, synchronization to GitHub, staging deployment, merge or production release.

## Rollback of this correction only
Stop local Node; restore the exact originals of routes/etf.js, httpdocs/etfCompare.html and install/INSTALL.md, verify original hashes, optionally remove only this new change directory, synchronize active development Drive. Do not roll back Phase 2 migration, UI correction, saved tokens, earlier evidence or keys.

---

# Historical installation instructions — December 22 and 21, 2026
**Retained verbatim for history and recovery. Completed earlier; do not re-execute.**

# WA etfService Phase 2 — UI correction installation and rollback
**December 22, 2026 — Step B delivery for owner manual Step C.**
Target only `C:\AppProjectwDB\WonderfulAppsRender`, branch `etfService`, baseline 904fc714f6cdb87f566bd3be5e8324656d98175f plus installed Phase 1 and Phase 2 uncommitted files. The authoritative active Google Drive folder is WonderfulAppsRender.

## Current installation — UI correction only
The owner confirmed Phase 2 migration succeeded (76 tables), development encryption key version 1 is valid, D01–D04 passed, and all ETF menu functions worked for sthink and eg (each now using separately obtained personal provider keys). Preserve those results. The old instructions below are historical only. **Do not run the migration again, replace .env, generate a new encryption key, remove saved keys, or change any database, Render setting, GitHub branch or production file.**

| Replace exact path | Original SHA-256 | Final SHA-256 |
|---|---|---|
| httpdocs/etfService.html | 4dd2fa23d2f03b67e7bde96e97159a596acde42bc63b299ceb0d9805eaf27769 | ccb9ffe24c9dd58f889c6a8ff0b0e6ebb39e2f3dd01a363ed18d9835db046962 |
| httpdocs/js/etfService.js | 4b7b4b6826d9f3d44c270962dcded65f71db44394fb368adb9773691230db8ed | 8608d73e31f9f97490c9b2ccbe23e877bb9b8cd818dab23f810260ac69c7216f |
| install/INSTALL.md | b6c08aa48608605fe4b99131e40cde2c408def591e4551d1ec19462b2c092ef6 | See SHA256SUMS.txt |

1. Confirm the active worktree is WonderfulAppsRender on etfService and the original file hashes above match. Stop if any differ. Stop local Node if running. Back up the three original files outside the active worktree/webroot using owner-controlled _COPY copies.
2. Extract the ZIP into a separate directory. Copy the two operational files and this install document to their exact paths. Copy the new `change/WA_etfService_Phase2_UI_Correction_2026-12-22/` directory; preserve all existing change evidence.
3. From the development project root verify exact installed files against the new manifest:
   ```powershell
   Get-Content .\change\WA_etfService_Phase2_UI_Correction_2026-12-22\SHA256SUMS.txt | ForEach-Object {
       if ($_ -match '^([0-9a-f]{64})  (.+)$') {
           $expected=$Matches[1]; $file=$Matches[2]
           if (!(Test-Path -LiteralPath $file)) { throw "Missing: $file" }
           if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower() -ne $expected) { throw "Mismatch: $file" }
       }
   }
   ```
4. Synchronize only the active development Google Drive copy, with no secrets. Restart local Node using the established local test environment and confirm wapps_test_v2.

## Targeted Step D
- UI-01: At desktop and narrow browser widths, check each provider has a compact black Setup Account Instructions button beneath its blue header. It is only as wide as the text plus padding; no duplicate Set Up Service or Data provider footer. Provider header, plan, status, masked field and existing credential controls remain.
- UI-02: Open all three instruction dialogs, verify exact provider URLs and step text (Tiingo step 5; Massive step 4), dismiss with Close and Escape. Links open a separate tab; existing accounts can sign in.
- UI-03: With an existing saved key, use Compare API Key for match and mismatch (does not consume provider quota), verify visible centered provider-specific result popup at the bottom provider card, Close/Escape dismisses and status remains. Test Connection once if quota allows. Do not unnecessarily change or remove a working key, or create a new account. Invalid replacement may be checked only using an approved test account, without exhausting quotas. Isolated fixture tests cover save, replace, remove, failure, quota, network and session reset.
- UI-04: Return to ETF Menu and reopen ETF Services; confirm saved/required readiness unchanged. Preserve all existing D05 results. The separate cache-specific proof remains outstanding; this package does not change caching.

## Rollback of this correction only
Stop local Node. Restore the exact two original operational files and install document from the owner's backed-up Phase 2 copies; verify original hashes. Remove only the new correction evidence directory if withdrawing the package. Synchronize the restored active development files. Do not reverse Phase 2 database migration, alter saved tokens or encryption keys, remove any earlier evidence, merge, commit, or deploy.

---

# Historical Phase 2 installation record — December 21, 2026
**Already completed in the development environment. Retained verbatim for evidence and recovery reference only; do not execute again.**

# WA etfService Phase 2 — installation and rollback
**December 21, 2026.** Step A approved; Step B candidate. Only WonderfulAppsRender, branch `etfService`, base 904fc714f6cdb87f566bd3be5e8324656d98175f plus accepted uncommitted Phase 1 and D04 correction. Authoritative active source is Google Drive WonderfulAppsRender. Production/main, GitHub, Render and actual databases are not changed by this package. No commit, push, merge or deployment authorized.

## Scope and prerequisites
Personal encrypted provider credentials and provider registry, status/check/compare/save/replace/remove, dynamic required-provider readiness, entry and menu controls, provider-dependent routes using personal credentials, preserved temporary comparison cache, ETF now Premium and available during development. This package supersedes only previous Phase 1 installation instructions, not accepted Phase 1 evidence. Existing unrelated applications, deferred WA Plans project and accepted Stage 6/reviseMore evidence remain untouched.

Use the existing local Node.js v24.22.1 installation and test DB wapps_test_v2. No new npm dependencies. Independent checks used Node v24.24.0 and controlled fixtures. Actual MySQL/provider/browser acceptance is outstanding. Never enter actual credentials in chat, test fixtures, screenshots, shell history or logs. Back up original files outside the public webroot/active worktree using owner-controlled _COPY copies. Do not copy original backups into httpdocs or Git.

## Exact file manifest

| Exact WA-relative path | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| httpdocs/etf.html | REPLACE | 21f74462f6044ad89835155f5e21f206a8d1de7d71c91f2ae47e11efea9e3477 | cdd55b1c8d81cf23c65f102d5a34bfd61bcb1807d22c8ec620bc6d8206923184 |
| httpdocs/etfService.html | REPLACE | 04982d1a9b5e919021249a1a8173539cdbaa490d4db27cb4c0f2a4d030a4f3a0 | 4dd2fa23d2f03b67e7bde96e97159a596acde42bc63b299ceb0d9805eaf27769 |
| httpdocs/home.html | REPLACE | 436ab3caa3dc1bb8f9bfdf427bd5729c312e0236e1fec1a5230d98ad61c11bd5 | 2e835ab848f5511e8bac27fbd1e87a689a698e5db42339aff7cc0744315dca52 |
| httpdocs/js/etfAccess.js | NEW | — | 4931f83baa5a24b84f5ce5dc631e54ae9dd2ed6e71daf67f02b21089feb51eba |
| httpdocs/js/etfService.js | REPLACE | 4dc673c947b1835876030aad92757be3a2728aca9263fac41e1a8cbd8c7f2408 | 4b7b4b6826d9f3d44c270962dcded65f71db44394fb368adb9773691230db8ed |
| httpdocs/subscription.html | REPLACE | ccb1fff56e153c8df9317d65828e99252be3b8077cc2952a9a4d047bb3ed6ab7 | a2aca7e4dccefe7bb352b89d05db45deda07f4541b158cfb6cadd5be8d754c78 |
| routes/etf.js | REPLACE | 690e40ca1aab5234b3a2fc8f7df064eedf31d2521a3fadc25b7e2430c41fccf8 | 1c45e52892ded61fe6bcf96e4ed29612577c436eb6d29183c4754d63b7cdd270 |
| routes/etfService.js | REPLACE | 0aa3b4bde76c2d5e885931495e1452f9d5cf1efdcd5b5d85437de3324de3ba6f | 3239c7d197faf0089940439f3421a82afadd3ec910fe0fa03c1005825dd5294f |
| server.js | REPLACE | f404222ee74dc04591b955dbefd36ae4bd4b641aecfb340168d6350008645a5a | c22b5a486760b2446292a67d48a7e4a8c9a8905189c4d7cf1a2be7dd8b1893ea |
| services/etfCredentials.js | NEW | — | 030201426a02bd6a0c86f784eb580c9e6024878478a26d7199478095c4f21d9d |
| sql/etfServicePhase2_test.sql | NEW | — | 3b5cf6395b8485aa321d55b638ac205c862eff036a6fda5a51dbe755f4c1016b |
| install/INSTALL.md | REPLACE (documentation) | 4b9c4eac94736821fa3425db2fdfe927b3f432f9512685662ef96c3c6e03e7d6 | See change/WA_etfService_Phase2_2026-12-21/SHA256SUMS.txt |
| change/WA_etfService_Phase2_2026-12-21/ | NEW evidence directory | — | Individual hashes in SHA256SUMS.txt (checksum file excludes itself) |

## Step C — install files, not run migration yet
1. Stop Node (Ctrl+C). In PowerShell:
   ```powershell
   cd C:\AppProjectwDB\WonderfulAppsRender
   git status --short --branch
   git rev-parse HEAD
   git check-ignore .env
   node --version
   node --env-file=.env -e "const {current}=require('./services/stage6Environment');console.log(current)"
   ```
   Expect etfService, Phase 1 local changes, wapps_test_v2, local mode. If branch/database or any original checksum differs, stop and reconcile; do not overwrite user edits. Check original SHA-256 using Get-FileHash -Algorithm SHA256.
2. Extract ZIP to a separate directory. Copy only listed operational/SQL files to the matching WA-relative paths and documentation/evidence to install/ and change/. Use existing manual synchronization process to the active development Drive only. Do not copy .env or secret backups to Drive.
3. Verify exact copied files using the manifest, e.g. from project root:
   ```powershell
   Get-Content .\change\WA_etfService_Phase2_2026-12-21\SHA256SUMS.txt | ForEach-Object {
       if ($_ -match '^([0-9a-f]{64})  (.+)$') {
           $expected=$Matches[1]; $file=$Matches[2]
           if (!(Test-Path -LiteralPath $file)) { throw "Missing: $file" }
           if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower() -ne $expected) { throw "Mismatch: $file" }
       }
   }
   ```
4. Do not start Phase 2 acceptance until encryption configuration and database migration have been separately authorized and completed.

## Separate authorization — development encryption key
The candidate reads ETF_TOKEN_KEY_VERSION=1 (default) and ETF_TOKEN_KEY_V1 (64 hex characters, 32 random bytes). Generate once in a private local terminal using Node:
```powershell
node -e "process.stdout.write(require('node:crypto').randomBytes(32).toString('hex'))"
```
Copy the resulting secret privately into the ignored local .env as ETF_TOKEN_KEY_V1=<generated value> and set ETF_TOKEN_KEY_VERSION=1. Do not paste it into chat, source, SQL, Git, or Drive. Do not regenerate on restart; retain a separate secure owner-controlled backup. The existing provider environment variables can remain for rollback but revised ETF code does not read them. Verify format without outputting key:
```powershell
node --env-file=.env -e "console.log('ETF key configured:',/^[0-9a-fA-F]{64}$/.test(process.env.ETF_TOKEN_KEY_V1||''))"
```
Do not configure Render or production during local Step C. When separately approved, local and staging that use the SAME test DB must use the SAME development encryption key (otherwise stored credentials cannot be decrypted across the two runtimes). Production must have a different key and database. For future rotation, versioned keys may decrypt older rows while new saves use the active version; bulk re-encryption/retirement is not implemented or authorized by this package.

## Separate authorization — test-only database migration
The file sql/etfServicePhase2_test.sql is prepared, NOT executed. Wait for explicit owner authorization before applying it. Latest authoritative dump SHA-256 70a864946c602d15eaddf1e26898c2c112769847cdd8b60f67fd1b81cfbf2669 confirms 74 tables, no new tables, AppID 8 currently Diamond (PlanID 4), cost category D, active 1, development 0; Premium PlanID 2 and existing Premium cost category B. Verify live state at migration time and take fresh test backup. SQL preflight (read-only):
```sql
SELECT DATABASE();
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='wapps_test_v2' AND table_type='BASE TABLE';
SELECT TABLE_NAME FROM information_schema.tables WHERE table_schema='wapps_test_v2' AND TABLE_NAME IN ('etfProviderT','etfApiTokenT');
SELECT AppID,AppKey,MinimumPlanID,CostCategory,Active,DevelopmentAvailable
FROM wapps_test_v2.AppT WHERE AppID=8;
SELECT PlanID,PlanName,PlanLevel,Active FROM wapps_test_v2.SubscriptionPlanT WHERE PlanID=2;
```
Expect selected test DB, 74, zero new tables, exactly (8,etf_investing,4,D,1,0), Premium (2,Premium,2,1). If any mismatch STOP; never replace existing credential tables. Execute the complete test-qualified migration once in test DB only, stop on an error (MySQL DDL implicitly commits; partial migration must be reconciled, not retried blindly). Expect ETFAppRowsChanged=1, exactly three active required providers, and TableCount=76. No credential data seeded. No production migration is included. **Do not change the production database or Render settings.**

## Step D — targeted local acceptance
Restart local Node only after migration and key configuration. Confirm test DB identity. Follow the approved P2-01–P2-08 plan and test_evidence.md. Test a Premium/development user, Standard/no-entitlement user and second authorized test user. Use your provider keys only in the masked local interface; valid/invalid/compare/test/replace/remove tests, modal navigation, records without keys, comparison/inventory/ETF Test, provider failure and quota behavior. Do not expose actual key values in console/network screenshots. Report only sanitized statuses and outcomes. Do not deliberately exhaust provider quotas; simulated failures cover those conditions. SQL integrity and real browser tests are not yet passed.

## Rollback
Stop Node, restore the eight replaced operational files and previous install document from exact owner backups, remove the three new operational/SQL files if withdrawing the candidate, synchronize only the corresponding development Drive source. Check original SHA-256 in manifest. No automatic SQL rollback: if migration was applied, export test database before rollback; preserve any encrypted credentials if desired in a private test-only backup with its matching key. To restore original AppT row after separate owner approval, use a guarded update scoped to test and exact migrated row (8, etf_investing, 2, B, 1, 1); restore MinimumPlanID=4, CostCategory='D', DevelopmentAvailable=0. Dropping the new tables destroys stored credentials and requires separate approval: drop etfApiTokenT before etfProviderT, only in test DB. If neither table was populated, it is still a separately authorized schema change. Do not destroy the encryption key needed for recovery. Old application uses prior shared keys; keep them unchanged until release decision. No unrelated table changes or destructive production recovery.
