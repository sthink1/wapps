# Wonderful Apps — etfService Consolidated Acceptance and Verification Report (CD-07)

**Date:** December 24, 2026 (America/New_York)  
**Status:** CD-01–CD-06 targeted local correction acceptance complete; CD-07 evidence consolidated for owner acceptance. **Production release remains on HOLD pending targeted independent engineering closure, exact candidate review, and separate owner authorizations.**  
**Suggested destination:** `WonderfulAppsRender/review/` (private evidence; exclude this report and detailed review/private migration artifacts from public Git staging).  
**Authority:** `My Drive/WonderfulAppsRender`, active `etfService` worktree at `C:\AppProjectwDB\WonderfulAppsRender`. Last confirmed committed/staging candidate was `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`; the correction packages were manually installed and synchronized after that commit. Last confirmed production/main checkpoint was `904fc714f6cdb87f566bd3be5e8324656d98175f`. Neither current Git HEAD nor fresh production/staging deployment status has been independently verified for the corrected candidate.

## 1. Governance and scope

Consulted root README, Core Programming Standards v1.0, Detailed Technical Standards v0.4.1, Standards Decision Register v1.0, and WA_File_Development_and_Delivery_Process.md v1.2 §B.1; current source and previously delivered correction evidence. Retain established A→B→C→D workflow, strengthened Standard #1, read-only authority, and prior accepted results. No implementation, DB action, repository, branch, Render, production, Google Drive or GitHub mutation performed by the assistant to prepare this report. The owner executed the previously approved test-only operations.

The correction outcomes address the December 22 independent reviews, their December 22/23 addenda, and defects discovered during CD-03 and CD-04. The final candidate combines the December 23 correction, the December 24 CD-03 opt-in snapshot retry correction, and the December 24 CD-04-INV-01 inventory correction. The private migration correction is a separate artifact, never part of the application installation.

## 2. Consolidated acceptance

| ID | Evidence | Disposition |
|---|---|---|
| CD-01 | Actual `wapps_test_v2`: pool limits 1 and 5 independently; 20 concurrent allocations and 20 unique IDs at each; rollback checked and temporary sequence removed. | PASS, owner-reported live |
| CD-02 | Original purchase verified; second purchase HTTP 200; simultaneous sales HTTP 200/400; excess sale rejected HTTP 400; 3 transactions, 3 unique IDs, 4 remaining shares; temporary records removed. Initial duplicate-purchase test was reconciled rather than treated as a pass. | PASS, owner-reported live |
| CD-03 | Two initial unsuccessful concurrent tests were investigated; MariaDB 12.3.4 reported snapshot isolation ON, REPEATABLE-READ; error ER_CHECKREAD/1020/HY000. Focused opt-in retry implemented without changing the legacy helper or DB configuration. | PASS after correction |
| CD-03 final | New test ID CD03-1798124651534; 5/5 concurrent POSTs HTTP 201; 1 weight, 3 activities/unique IDs, 2 budgets/unique IDs and 2 unique recurrence IDs; linked weight and recurrence details verified. Full weight update HTTP 200, revised weight 151, both links verified, 4 activities/unique IDs. | PASS, owner-reported live |
| CD-03 cleanup | Exact identity verification and endpoint-specific deletion of 2 weights, 6 activities, 6 budget records across the three attempts; 14/14 successful; no remaining matching primary records. | PASS; no independent DB-level check of recurrence/link rows beyond application response and route behavior |
| CD-04-A | sthink Compare loaded normally without errors. | PASS, owner-reported live |
| CD-04-B | Inventory generated; missing quote displayed N/A, but subtotal/grand total were suppressed. Follow-up CD-04-INV-01 fixed that display/aggregation defect. | PASS after correction |
| CD-04-INV-01 | Confirmed live Inventory report, missing-price behavior, subtotal/grand-total math and explanatory message as expected; print verification also confirmed. | PASS, owner-reported live |
| CD-05-A | Browser row coverage 5→25→5→25 with eight available symbols; initial request 1; subsequent count 2 maintained through reduction, re-expansion, sort/order and repeated Load. | PASS, owner-reported live |
| CD-05-B | After switching from sthink to eg, CachedCategories, LoadedCoverage, CurrentTableRows, PastTableRows and ComparisonRequests all 0. | PASS, owner-reported live |
| CD-06-A | Temporary Massive deactivation in test DB: one row changed; both Active and Required flags set to 0 to honor table constraint. | PASS |
| CD-06-B | eg: inactive Massive card, remove-only controls, 2 of 2 required verified. | PASS |
| CD-06-C | eg's saved Massive credential removed; card disappeared; existing Tiingo/Finnhub connections preserved. | PASS |
| CD-06-D | sthink's inactive Massive card and saved credential remained present. | PASS |
| CD-06-E | Restored Massive Active/Required flags to 1; exactly one row changed; sthink returned to 3 of 3 verified without entering a new key. | PASS |
| CD-06-F | eg re-saved existing Massive key via Verify & Save; 3 of 3 verified, including reopening ETF Services. | PASS |
| CD-07 | Consolidated report, exact current corrected-file checksums, release-condition reconciliation. | Prepared; owner acceptance of report pending |

**Evidence boundaries:** CD-03 success does not prove a retry actually occurred in the successful run; the retry mechanics were independently exercised in simulation. CD-04 normal browser function and actual missing-quote behavior were observed; controlled provider-limit, plan-denial, outage, late rejection, bounded concurrency, fallback and incomplete-result cache exclusion are independently simulated evidence, not deliberate live provider-limit tests. CD-05 counts browser-to-WA comparison requests, not underlying provider call counts or a real 60-minute TTL expiry. CD-05-B establishes browser session clearing, not an independent live cross-user backend cache challenge. CD-06 credential restoration proves functional readiness; a new encryption nonce/verification metadata may legitimately differ from the original stored credential. No restored key or token is displayed or recorded here.

## 3. Standard #1 — functional preservation and independent test evidence

The three owner-approved application packages include full-file replacements, complete original-to-final unified diffs, separate per-file verification reports, original/final SHA-256 manifests, executable test fixtures, actual logs and rollback instructions. The December 23 application package has 14 delivered paths (including an editor-settings file already matching Drive); CD-03 adds one operational path and revises two existing routes and INSTALL.md; CD-04-INV-01 revises the HTML and INSTALL.md again. The final union is 15 unique paths, not 20 distinct files.

| Verification | Result |
|---|---|
| Exact original-to-final comparison, hunk accounting, structural and functional impact review | Completed per package; zero unexplained differences reported |
| Dec 23 independent isolated fixture tests | 27/27 (11 credential/ETF route tests, 8 allocation/helper, 7 UI, 1 browser cache simulation) |
| CD-03 independent isolated actual-code tests | 28/28; exact forward/reverse reconstruction 4/4; actual JS syntax 3/3 |
| CD-04-INV-01 isolated actual inline JavaScript tests | 12/12; exact forward/reverse reconstruction 2/2 |
| Exact delivery ZIP checks | Passed per package; correction retests performed against exact extracted deliverables |
| Independent simulated test total | 67/67 across packages (test executions, not necessarily unique scenarios) |
| Final current corrected file SHA-256 comparison against Google Drive | 15/15 exact matches, this report's fresh read-only metadata comparison |
| Live owner acceptance | CD-01–CD-06 completed as above; actual Inventory print verification confirmed after browser was unavailable in isolated environment |
| Independent final engineering review | Pending; self-produced build/test evidence is not the independent release review |

### Final correction-file identity (December 24)

The expected SHA-256 was computed from the last delivered complete file for each path. Drive reported the same SHA-256 for each exact path in the active WonderfulAppsRender folder; no local Windows or Git worktree access was assumed. These 15 paths are the union of the three final correction packages, not the entire branch diff or proof of a clean worktree.

| WA-relative path | SHA-256 (delivered = Drive) | Latest delivery | Result |
|---|---|---|---|
| `.vscode/settings.json` | `f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec` | Dec 23 correction | MATCH |
| `CLAUDE.md` | `f83ef9b3f96abcfa08450d3224dca1f5312177bae06b7796dba0143d9f81c6fd` | Dec 23 correction | MATCH |
| `dbConnection.js` | `461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60` | Dec 23 correction | MATCH |
| `httpdocs/etfActivity.html` | `c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094` | CD-04-INV-01 correction | MATCH |
| `httpdocs/etfCompare.html` | `987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94` | Dec 23 correction | MATCH |
| `httpdocs/js/etfService.js` | `bc6e66cc10596e72ced82bebfff23b5d8e1989eef33a80ee60befcf79bbdbf46` | Dec 23 correction | MATCH |
| `install/INSTALL.md` | `93fbc2837bfa9b4bebd0de0c380ef49175f82f93c028ecac510001b0e3ab10da` | CD-04-INV-01 correction | MATCH |
| `README.md` | `0f02d85c47395b7f5856fde1c691dbb6856068f1e4525bc82626def5f71a6b5e` | Dec 23 correction | MATCH |
| `routes/activities.js` | `b16bd969fdb238229fb7b6de972fdc2da0cf6663803d4145c50383b91e5691fa` | CD-03 correction | MATCH |
| `routes/budget.js` | `ef62e84b09750207112ab580949e5d76ddfd4fb3ad844c69279c2acceaf5cdaf` | Dec 23 correction | MATCH |
| `routes/etf.js` | `ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688` | Dec 23 correction | MATCH |
| `routes/weights.js` | `f1d60708292e0e796f3795b4322b6b86a71d9a97db0f7afd1bf5dcc95a9b137a` | CD-03 correction | MATCH |
| `services/etfCredentials.js` | `ef785e0ed5a6ad5e9cdbad801cc305efb3a4336775a8c9e80a6e9039044f1217` | Dec 23 correction | MATCH |
| `TechSummary.md` | `e104b945636302e74490adf242f44b54e0107141ce6a99a917b472344ac602aa` | Dec 23 correction | MATCH |
| `utils.js` | `cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556` | CD-03 correction | MATCH |

### Delivery archive identities

| ZIP | SHA-256 |
|---|---|
| WA_etfService_Independent_Review_Correction_2026-12-23.zip | `81de55535a733673d14e39965bd46003ba593c718d7e93f9b81d56beec36063c` |
| WA_etfService_CD03_Snapshot_Retry_Correction_2026-12-24.zip | `0452579a414ae67ee25a356a3e140f54d28f8aff535b8d7831495781a596b444` |
| WA_etfService_CD04_INV01_Inventory_Totals_Correction_2026-12-24.zip | `1331a6f0c136cd765f83745b8fdcf900f437b3eb03fc5a2883f39a1af43e02df` |
| WA_etfService_Private_Migration_Correction_2026-12-23.zip (private, not application installation) | `e775c7dd30688ee16815afc11e77cb14c88f661b2642c9b3d6c352e17e539342` |

Earlier accepted Phase 1 and Phase 2 delivery evidence, review records and exact staging baseline remain in prior artifacts; no reclassification or deletion.

## 4. Independent-review finding reconciliation

Reviewed the two original December 22 reports and December 22/23 addenda in the active review folder. Their FAIL/HOLD decisions predate the corrections and must not be overwritten. This matrix describes correction evidence and its limits, not independent closure:

| Original finding | Current correction evidence / remaining disposition |
|---|---|
| Claude F-01 / Codex ETF-IR-001 (provider rejection/pool deadlock) | Corrected provider processing so no DB lease is held during external calls, bounded work, safe rejection update; isolated tests exercised affected paths. Independent reviewer must verify exact final source and controlled saturation/rejection handling. CD-01–03 live allocator/record tests supplement, not substitute for rejection-specific independent evidence. |
| Claude P-01 (existing nested allocator lease in main) | Corrected selected ETF, Weights, Activities, and Budget scope; actual CD-01/02/03 passed, including opt-in callback replay correction. Broader unrelated audit not reopened. |
| F-02 / ETF-IR-002 (partial/fallback loss) | Corrected safe provider-limit/plan and incomplete result behavior, bounded request work; simulated failure paths pass, CD-04 nominal browser and observed missing-price report verified including totals. Independent retest pending. |
| F-03 / ETF-IR-003 (Compare safe message) | Corrected display and verified isolated failure paths; live nominal load confirmed, deliberate live quota exhaustion not required. |
| F-04 / ETF-IR-004 (inactive saved-key removal) | Corrected owner-scoped removal and UI; CD-06 A–F passed live; provider configuration and credential readiness restored. |
| F-05 / ETF-IR-005 (Premium display before activation) | Release sequencing condition retained: no activation until corrected code is Live, independently accepted and separately approved. |
| F-06 / ETF-IR-006 (unrelated editor setting) | Restored intended main/Drive setting; accurate current checksum confirmed. Review actual branch diff before commit/merge. |
| ETF-IR-007 (documentation drift) | README/CLAUDE/TechSummary updates delivered and current 3/3 checksums verified. |
| F-07 quota / Codex residual quota | Row coverage cache and partial exclusion corrected; CD-05 passed. Provider limits, cold cache, repeated incomplete fetch, ALL/nocache use and external policy remain bounded operational/residual issues; no redesign authorized. |
| ETF-IR-008 (migration and package coverage) | Addenda reviewed original loose SQL; corrected private migration and rollback artifacts remain subject to independent exact-package review and MariaDB rehearsal. |
| M-01 / ETF-SQL-001 (missing sequence) | Private revised SQL adds sequence row atomically, requires exact guard and sets value to 5; next normal ID must be 6 in rehearsal. |
| M-02 (ID collision) | Guard refusal preserved; fresh production preflight before import, no forced overwrite. |
| M-03 / ETF-SQL-002 (rollback) | Private import and entitlement rollback artifacts prepared; isolated logical checks passed, actual independently controlled MariaDB rehearsal still required. |
| O-01 public Git and One Tree disclosure | Owner chose to defer changing GitHub visibility. Preserve One Tree findings, keep new detailed review, dumps, private migration, key material and temporary backups out of public Git. No general review or visibility change authorized. |

### Private SQL status

The prior production schema preparation (76 tables, exactly three providers, zero credential rows at the time, legacy entitlement unchanged) was owner-reported and independently reviewed as source. **Do not rerun schema creation.** The exact reviewed entitlement activation script remains conditionally acceptable, not authorized. No test encrypted credential may be imported with a different production key.

Corrected eg private migration package contains:

| Artifact | SHA-256 |
|---|---|
| sql/etfService_eg_production_records.sql | `7574422fcc0d153801ff921d11f48d06b35f88517f2174de48a7e3eb9bf15a97` |
| sql/etfService_eg_production_records_rollback.sql | `acb12b899b15d853e0155fdc8bf09d2c3f374311b41c944210ee6e4972571ff7` |
| sql/etfService_production_entitlement_rollback.sql | `93dd762e345446defc881eded016628d605d5151b81dcd7f038a49dd86c625e6` |

The owner confirmed eg's 11 records are to be retained. Corrected migration expects 1 category, 5 symbols, 5 activities plus 1 exact sequence row; no test token/account migration. SQLite logical verification includes import, duplicate refusal, guarded reversal, refusal after modifications/advanced sequence/extra dependencies, wrong database and unexpected sequence guards. It does not certify MariaDB dialect, locking, atomicity or production state. Review and rehearse on an isolated clone with fresh authorized snapshots before separately authorizing execution.

## 5. Preserved evidence and explicit deferrals

- Phase 1 verification via Tiingo and token rejection; Phase 2 three-provider personal encrypted credentials, setup instructions, safe popups, navigation, provider readiness, manual transaction access and entitlement behaviors; existing D01–D07, UI-03 and inventory-symbol acceptance; earlier ST-01–ST-03 Render staging acceptance at fc3b2ce. These are historical accepted results, not a new claim that corrected code is already deployed.
- Lower-membership live denial was deferred because available test users were all at least Platinum in the inspected snapshot; prior simulated authorization evidence remains.
- Test and production use separate encryption keys; test local/staging share the test DB and corresponding key. No key value recorded; do not transfer test encrypted tokens.
- ServicePlanT and ServicePlanResourceT tracking/plans project is deferred to after etfService. One Tree and existing Stage 6 deferred findings remain open. GitHub private decision deferred. Existing localStorage modernization (D08), provider terms/licensing and quota policy residuals remain unchanged. No broad security or standards-compliance certification.
- Test-only users and records not migrated, except eg's specific owner-approved record set. Existing accepted production operations preserved.

## 6. Recommended next action and release gates

1. Obtain owner acceptance of CD-07 report. Keep the report/private review materials out of public Git; the owner manually places the Markdown in the private review folder if desired.
2. Return current exact corrected candidate and all relevant change evidence to bounded **independent** engineering reviewer(s), using existing reviewer reports/addenda. Ask them to close or explicitly disposition each affected finding, including actual MariaDB pool/rollback/rejection/fallback evidence and the two focused corrections, exact current source/package verification, and a disposable MariaDB rehearsal of private SQL (including next ID 6 and failure/rollback/guard cases). Supply the private package through an authorized private channel; do not copy SQL or records to public Git. Preserve all earlier accepted results.
3. After independent closure and explicit owner approval, verify the actual local `etfService` worktree status, exact changes from last committed baseline, absence of secrets/dumps/_COPY/security reports, and final source checksums. Commit and push only the authorized application files. Confirm corrected exact commit Live on staging, staging identity and targeted regression checks. Earlier staging acceptance remains valid for its own commit.
4. Separate owner approval for merge/deploy: fresh production backup, verify production schema identity and separate encryption key without exposing it; deploy corrected code with old entitlement retained; verify exact production commit Live, production origin/database and targeted health.
5. Separate approval for optional eg selective import, with fresh DB/user/collision/sequence preflight, independent MariaDB rehearsal, rollback and backup verified, quiesced writes and exact post-check. Follow the agreed sequence of code Live → selective import (if authorized) → entitlement activation; confirm order with owner and reviewers before execution. If guard refuses or outcome uncertain, stop; never blind retry or restore test dump wholesale.
6. Separate owner approval of entitlement activation via exact reviewed guarded script; verify one changed row and exact post-state, then targeted production acceptance. Rollback entitlement before or with restoring old code; private record rollback has separate guards and authorization. Do not re-run completed schema migration.

**Recommendation:** Accept CD-07 as consolidated local acceptance/evidence, not release authorization. No new branch, commit, merge, deployment, entitlement migration, private import, or production DB work is authorized by this report.

