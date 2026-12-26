# Wonderful Apps — FC-03 Targeted Independent Engineering Review

**Date:** December 25, 2026  
**Project:** etfService — FR-01 and FR-02 final correction closure  
**Status:** FC-01 and FC-02 bounded acceptance complete; release HOLD pending FC-03, final commit/staging verification and separate owner authorization.

## 1. Assignment and limits

Claude and Codex, acting as the two existing independent reviewers, are requested to independently determine whether the December 25 correction addresses the outstanding concurrent ETF sale snapshot conflict (FR-01) and the narrow Compare page session-cleanup issue (FR-02). This is a final targeted closure review, not a new project-wide security, standards or production-readiness audit. Preserve all earlier reports, accepted tests, decisions, and deferred findings.

The owner has approved and installed the December 25 package locally and reports synchronizing it to Google Drive. The correction has not yet been reported committed. Do not assess the old Git commit alone as if it contains these corrections. Identify any material new blocker discovered directly in this limited scope, with evidence, severity, reproduction and implications. Do not implement corrections.

## 2. Authority and access

Start with the active authoritative WonderfulAppsRender root README.md, mandatory Section 0. Consult the applicable approved standards:
- standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md (approved Core v1.0)
- standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md (approved Detailed v0.4.1)
- standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md
- standard/WA_File_Development_and_Delivery_Process.md v1.2, Section B.1
- CLAUDE.md, TechSummary.md, relevant dependencies and exact source.

Apply the owner-approved A→B→C→D process and strengthened Standard #1. Use the latest authoritative test dump for needed schema inspection; it is a snapshot, not proof of live state. No live database query is necessary for this assignment.

**Claude:** Google Drive only. Active folder: https://drive.google.com/drive/folders/1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9 . Review folder: https://drive.google.com/drive/folders/1a82IPZj_dTa0_IVMeUzN2F11boxbS-4L . Inspect synchronized files, manifests and complete comparisons. Do not assume direct Windows, GitHub, Render or WA database access.

**Codex:** local VS Code worktree C:\AppProjectwDB\WonderfulAppsRender and read-only GitHub sthink1/wapps. Inspect local installed bytes (including uncommitted candidate), compare the baseline commit's blobs, and identify the actual branch/HEAD/status. The production worktree C:\AppProjectwDB\WonderfulAppsProduction is protected. Do not assume Google Drive or hosted DB access. Use read-only Git operations (e.g. git --no-optional-locks status --short --branch, git rev-parse HEAD, git diff --no-ext-diff HEAD -- <paths>). Do not stage, commit, fetch with ref updates, reset, checkout or modify files.

Last verified/reported baseline:
- etfService: a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40 (December 24)
- main: 904fc714f6cdb87f566bd3be5e8324656d98175f (December 19)
- Current candidate: December 25 owner-installed correction overlay to etfService; no new SHA asserted.
- Prior staging accepted commit was fc3b2ce; do not assume either the December 24 commit or the corrected overlay is Live.
- Production release, merge, database changes and entitlement activation remain on hold.

No writes to WA source, configuration, GitHub, branches, Render, hosted DBs, provider accounts, production or test environment. If testing independently, copy only the needed source to disposable scratch, disable real provider calls, use synthetic users/records, avoid credentials and project .env, and clean up. No private token, encryption key, dump data or user-specific secrets in reports. The only requested report-file exception, consistent with the earlier owner-authorized review workflow, is saving your own new Markdown report in the designated review folder; if your interface or authorization cannot support that, return a standalone Markdown file for the owner to install. Do not edit the brief or prior reports.

## 3. Exact correction provenance

Delivery: WA_etfService_Final_FR01_FR02_Correction_2026-12-25.zip. Reported delivery ZIP SHA-256:
`350c9e4eeda49d20bdc30be6c7da3bfa103035634dd3d517a1cd2db4d051d493`.
Do not assume the archive itself is available to either reviewer; if it is not, review the installed files and manifests and report that limitation.

Evidence directory: change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/ .
Read VERIFICATION.md, all three standalone verification documents, unified diffs, ORIGINAL_SHA256SUMS.txt, FINAL_SHA256SUMS.txt, PACKAGE_SHA256SUMS.txt, sales.test.cjs, compare.test.cjs, structure.py, and logs. Read install/INSTALL.md's new final-correction section; prior installation history is preserved.

| Path | Expected original SHA-256 | Expected installed SHA-256 |
|---|---|---|
| routes/etf.js | ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688 | 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1 |
| httpdocs/etfCompare.html | 987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94 | a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084 |
| install/INSTALL.md | 93fbc2837bfa9b4bebd0de0c380ef49175f82f93c028ecac510001b0e3ab10da | b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8 |

Unchanged dependencies:
- utils.js: cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556
- dbConnection.js: 461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60

Independently check accessible hashes on exact bytes, accounting for Git/Windows CRLF only with demonstrated transformations. Compare originals to exact installed source and account for every hunk; if a baseline is not directly accessible, reconstruct in scratch from the complete reverse patch and compare its hash to December 24 review evidence. Do not silently substitute a rendered Drive preview for raw bytes. Document limits. Read both December 24 independent reviews and CD-07 in review/; retain December 22 reports and addenda.

## 4. FR-01 — concurrent sales, snapshot-retry correction

Claude's December 24 review confirmed callback-phase ER_CHECKREAD at the shared user sequence update under snapshot isolation when simultaneous different-symbol sales used ordinary withTransaction. The authorized correction switches only the sale transaction to the already-existing opt-in withSnapshotRetryTransaction; adds an import and explanatory comment. No new retry implementation, SQL, provider call, route, schema, isolation setting, helper or unrelated route change.

Independently examine:
- Exact original/final sale callback equivalence; ownership, symbol locking, fresh holdings and oversale checks, sequence allocation and insert on the same connection.
- Full callback replay only for eligible callback-phase ER_CHECKREAD, successful rollback and release before retry, bounded attempts; no replay on begin failure, rollback failure or uncertain commit. No external side effect or response inside replayable callback. Unique IDs, atomic rollback and controlled response semantics; ordinary buy path unchanged.
- Whether the actual FC-01 evidence is sufficient to close the finding. Reuse it; do not repeat the entire stress suite merely to duplicate accepted evidence. Perform any independently necessary targeted scratch check and distinguish actual MariaDB from models.

### FC-01 accepted evidence (independent Codex execution; PASS-BOUNDED)

Exact installed sale source and both unchanged dependency hashes verified before/after. Disposable MariaDB 12.3.4, innodb_snapshot_isolation ON, REPEATABLE-READ, loopback only, synthetic user and dump-derived schema. Actual Express HTTP, express-validator, mysql2, routes, transaction helper, allocator; synthetic authentication fixture, provider calls disabled.

| Case | Pool 1 | Pool 5 |
|---|---|---|
| FC-01-A four distinct sales × 5 | 20 HTTP 200, zero unexpected failures | 20 HTTP 200, 23 actual snapshot retries |
| FC-01-B two distinct sales × 20 | 40 HTTP 200 | 40 HTTP 200, 20 actual snapshot retries |
| FC-01-C mixed buy/sale × 5 | 10 HTTP 200 | 10 HTTP 200, 5 actual snapshot retries |
| FC-01-D concurrent same-symbol oversale | 200 + 400, remaining 3 of 10 | Same |
| FC-01-E integrity/negative cases | 3 success + 5 intended failures | Same |

Total across both suites: 148 successful HTTP requests and 12 deliberate unsuccessful requests; zero unexpected failures. All committed IDs unique. Actual insert and duplicate-key failures rolled back both insert and sequence allocation; later valid IDs contiguous; foreign symbol, invalid input and oversale refused without allocation. Pool-5 A–C exercised 48 real snapshot retries. Final holdings, ID counts and sequences reconciled. Scratch resources removed. No live WA DB or provider contacted. The 16/16 installed-source modeled cases separately cover unsafe-to-induce begin, rollback/connection destruction, uncertain commit, exhaustion and unrelated errors; do not claim those were actual MariaDB failures. Ask Codex to preserve its detailed FC-01 execution evidence and Claude to examine the report/evidence, not represent it as Claude's own run.

## 5. FR-02 — ETF Compare session isolation

Authorized change: invalidate and clear prior user data on detected session change/logout/401; prevent stale asynchronous responses or user interactions from repopulating data. Inspect exact HTML and JS changes plus shared-session dependency boundaries. No global auth redesign, polling, provider calls, API/credential policy, layout, CSS, calculation, TTL, or other app changes.

Examine latch, original session token comparison, explicit logout, category/load generation, guarded async success/error paths (including category list and inventory-symbol lookup), 401 handling, clearing visible/current/past/allocation tables, cache/coverage, category choices, selected investments, summary, modal visibility, totals and highlighting, and disabling Invest. Check guarded sorting, row changes, allocation, summary, clipboard and print, focus/visibility/pagehide/pageshow/storage events. Check late network/JSON completions, cross-tab logout and account change isolation. No prior token adoption or cross-user cache reuse; preserve valid same-session behavior, incomplete warnings/no partial caching and provider quota controls. Scope does not guarantee revocation of previously printed/copied artifacts or instant detection of an unobservable idle same-tab storage change.

### FC-02 accepted evidence (owner's actual localhost browser unless specifically labeled)

| Case | Observed result | Disposition |
|---|---|---|
| FC-02-A | On sthink's incomplete comparison, 8 current/8 past rows and empty cache before invalidation; after deliberate same-tab logout flag plus loadTables, zero current/past/allocation rows, cache, loaded coverage, inventory symbols and selected investments; one placeholder category; Invest disabled, summary cleared, session invalidated, zero additional comparison requests | PASS-BOUNDED: visible state cleared; real cache initially empty |
| FC-02-B | As eg, a complete MagSeven comparison with 5+5 rows and populated cache; normal Logout in second tab of same Incognito window caused first tab to automatically reload without manual refresh. Prior rows absent, category reset, Invest disabled. Old temporary console function absent (navigation evidence); owner confirmed fresh check returned CurrentRows=0, PastRows=0, CachedCategories=0, LoadedCoverage=0, CategoryOptions=1, InvestDisabled=true, ComparisonRequests=0 since reload | PASS-BOUNDED: actual populated-cache logout/reload; not a measured pre-reload network trace or independently tested account-switch scenario |
| FC-02-C | Exact final embedded script synthetic DOM tests cover delayed category/Compare/inventory fetch/JSON, stale load generation, cached inventory success/error, invalidated session and 401 | Automated PASS; real deliberately delayed response not separately exercised |
| FC-02-D | eg's provider keys produced actual price information in both tables. Initial 25-row selection had 5 entries per table; cache contained exactly 5 current and 5 past MagSeven rows. Switching 25→5→25, changing sort to 1M and order to Ascending retained one category, coverage 25, valid session and 0 additional comparison requests. Initial assumption of 8 was based on sthink, not eg. | PASS for tested price retrieval and cache controls |
| Partial case | sthink's MagSeven provider-limited load displayed warning and retained 8+8 rows with N/A, cached categories 0, coverage 25, valid session; no repeated provider calls requested | PASS for bounded incomplete-response handling |

FC-02-A's usage tracking message after deliberately invalidated session was observed; no backend log inspection or unrelated tracking regression claim. Browser tests do not independently prove actual provider request counts, 60-minute expiration, every browser/device/lifecycle, or final investment/clipboard/print workflows. Prior accepted Inventory print and Compare tests remain distinct. Exact final script model 25/25 includes those interaction guards and normal synthetic equivalence; distinguish models from live browser.

Use the evidence above as accepted owner/developer/Codex evidence, not as a second reviewer's own test execution. Independently assess FR-02 adequacy using actual source and targeted scratch fixtures as necessary. Do not repeat real market-data loads or create accounts.

## 6. Enhanced Standard #1 verification and preservation

Report all five B.1 levels against the exact three-file candidate, using N/A with rationale for operational structural/test portions of documentation:
1. Original identity and complete exact final source comparison, per-hunk authorization; zero unexplained differences required.
2. HTML/CSS/JS and relevant structural/dependency equivalence; unchanged business/interface contracts.
3. Functional/security impact examination and preservation of previous results, explicit scope.
4. Independent functional and regression testing: distinguish own execution, prior actual FC-01, owner browser evidence, developer modeled cases (16/16 sales, 25/25 Compare), syntax/static tests and pending/limited coverage.
5. Exact delivery/package/installed hash verification. Report what was directly checked, archive availability and any manifest limitation rather than assuming ZIP contents. Developer final extraction verified 19 members and all three operational/documentation path hashes. Original/final patch reconstruction 3/3; structural 2/2; no unexplained differences reported. These are developer evidence pending independent assessment.

Retain all previously accepted Phase 1/2, D01–D07, UI-03, inventory-symbol, CD-01–CD-07 (including CD-03 actual MariaDB snapshot correction and 14-record test cleanup, CD-04 INV01 totals and print, CD-05 cache, CD-06 inactive provider), ST-01–ST-03, previous independent resolution and migration/rollback rehearsals. Prior tests apply to their tested artifacts/environments; no blanket certification.

Preserve production schema preparation already accepted; do not rerun schema. The selective eg test-record import and both rollbacks/entitlement scripts passed disposable rehearsals; production execution is separately conditional, not authorized by review. Retain only owner-approved eg test records (11 business records plus required sequence state), not test tokens. No wholesale dump replacement or copying test credentials. Both final reviews' fresh preflight/backup/collision/identity/sequence and quiescence conditions, entitlement sequencing, rollback and staging verification remain. Lower-membership live denial deferred, residual quota and browser limitations retained. One Tree, broader WA standards, D08 modernization, GitHub privacy (owner deferred), WA tracking plans, native applications remain out of scope. No new findings are silently waived.

## 7. Required independent report and next gates

Deliver a concise standalone report with:
- Reviewer identity, date, recommendation (PASS / PASS WITH CONDITIONS / HOLD), exact candidate reviewed, provenance, read-only compliance.
- FR-01 and FR-02 each CLOSED, OPEN or CONDITIONAL with reproducible evidence, rationale, severity and residual conditions; clearly distinguish own independently executed tests from evaluated prior evidence.
- B.1 five-level table, exact source/manifest checks, unexplained differences if any, actual versus simulated test evidence, limitations.
- Preservation matrix or concise references to prior accepted findings, outstanding release conditions, and any directly material blocker.
- Explicit statement no commit, deployment, production SQL, live entitlement activation or main merge authorized. No secret values, actual provider requests or live database modifications.

Suggested filenames in the existing review/ folder:
- WA_etfService_Claude_FC03_Targeted_Independent_Engineering_Review_2026-12-25.md
- WA_etfService_Codex_FC03_Targeted_Independent_Engineering_Review_2026-12-25.md

Use the actual report completion date if later. You have authority to place only your own new report in the review folder as requested by the owner; if technically unavailable, provide the report separately for owner installation. Do not alter other files or Git state.

Stop after reporting. The coordinator will reconcile the two independent dispositions. FC-04 requires owner's separate approval to commit/synchronize and verify the exact corrected staging candidate Live, with focused checks, not repeat all prior acceptance. FC-05 records consolidated acceptance and any conditions for subsequent separately authorized production release, selective import and entitlement activation. The owner controls the final decision.
