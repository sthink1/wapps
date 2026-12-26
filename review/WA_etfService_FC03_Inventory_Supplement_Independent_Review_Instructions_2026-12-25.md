# Wonderful Apps — FC-03 final targeted independent review supplement

**Issued:** December 25, 2026
**Project:** etfService
**Purpose:** Close the final Inventory Report reconciliation correction and any outstanding FR-01/FR-02 independent review; preserve all previously accepted evidence.
**Status:** Owner accepts INV-A through INV-C (within their documented limits). Production HOLD pending independent review reconciliation, final commit/staging verification and separate owner authorization.

## 1. Assignment and scope

Claude and Codex are the two independent engineering reviewers. This brief supplements, not replaces, `review/WA_etfService_FC03_Targeted_Independent_Review_Instructions_2026-12-25.md`. Read that brief and retain its findings, evidence, limitations and release gates. December 25 involved two successive packages: FR-01/FR-02 (concurrent sales and Compare session cleanup), then Inventory Reconciliation (Option A).

- **Claude:** Complete the FR-01/FR-02 portion of FC-03 if your own report is not already complete; if complete, reference its disposition and verify unchanged relevant source. Independently assess the Inventory correction below.
- **Codex:** Your existing `WA_etfService_Codex_FC03_Targeted_Independent_Engineering_Review_2026-12-25.md` records PASS WITH CONDITIONS and FR-01/FR-02 CLOSED for the reviewed installation. Do not rerun that review or the FC-01 stress tests. Verify the previously reviewed operational files/dependencies are unchanged; independently assess only the later Inventory correction and cumulative installer changes. Retain your reduced-schema qualification and release conditions.

The coordinator found the Codex FC-03 report in the Render Drive review folder; Claude's corresponding FC-03 report was not located in that folder at issuance. Do not infer that an unlocated report is unfinished: if it exists, use it as prior evidence. Preserve each reviewer's independent judgment. Identify any material new release blocker directly related to the authorized scope, with reproducible evidence; do not implement a fix or launch a project-wide audit.

## 2. Authority, access, and permitted actions

Active source authority: My Drive/WonderfulAppsRender, not historical My Drive/wonderfulApp or the production worktree.

Read root README.md §0 and applicable AGENTS.md, CLAUDE.md, TechSummary.md. Consult the installed owner-approved standards and versions:
- standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md (Core v1.0)
- standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md (Detailed v0.4.1)
- standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md and approved later clarifications
- standard/WA_File_Development_and_Delivery_Process.md v1.2, §3 B.1 (December 10 enhanced Standard #1)
- current affected code, relevant earlier evidence, and, only if necessary, the latest authoritative test dump schema. No live DB query is needed for this frontend supplement.

**Claude (Google Drive only):** [Render root](https://drive.google.com/drive/folders/1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9); [review folder](https://drive.google.com/drive/folders/1a82IPZj_dTa0_IVMeUzN2F11boxbS-4L). Inspect synchronized exact raw files, not converted previews. Do not claim access to Windows, GitHub or hosted systems. If comparing older bytes, use verified earlier copies or reconstruct in isolated scratch using the complete reverse patch and check against original manifests. Report inaccessible evidence explicitly.

**Codex (VS Code/local and read-only GitHub):** C:\AppProjectwDB\WonderfulAppsRender on etfService; repository sthink1/wapps. Examine local installed bytes including uncommitted files. Use read-only commands such as `git --no-optional-locks status --short --branch`, `git rev-parse HEAD`, `git diff --no-ext-diff HEAD -- <paths>`, and `git show <commit>:<path>`. Do not fetch with ref updates, stage, commit, checkout, reset, push or merge. C:\AppProjectwDB\WonderfulAppsProduction is protected; no routine edits. Do not assume Google Drive access.

Last verified/reported development HEAD / origin tracking ref at earlier FC-03: a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40. Last reported main: 904fc714f6cdb87f566bd3be5e8324656d98175f. Current candidate includes the two owner-installed December 25 overlays; no later commit is asserted. Prior Render staging acceptance was on fc3b2ce, not the new candidate. Check actual state and report discrepancies rather than treating the old commit as current source.

No writes to source, config, previous reports, GitHub, branches, production/staging, Render, hosted databases or providers; no use of real credentials or project .env. All independent testing must be offline in disposable scratch copies with synthetic data/stubbed external calls, with cleanup. Do not read or reproduce secret tokens, encryption keys, personal records or dump contents in the report. The sole authorized exception is creating your own new Markdown review report in the existing review folder, as the owner previously authorized for independent reviewers. If unavailable, deliver the new report separately for the owner to install. No other changes.

## 3. Provenance and exact candidate

First package: WA_etfService_Final_FR01_FR02_Correction_2026-12-25.zip. Earlier brief and evidence directory `change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/` remain applicable. Verify unchanged operational sources against:

| File | Expected raw SHA-256 |
|---|---|
| routes/etf.js | 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1 |
| httpdocs/etfCompare.html | a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084 |
| utils.js | cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556 |
| dbConnection.js | 461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60 |

Second package: WA_etfService_Inventory_Reconciliation_2026-12-25.zip. Developer-reported ZIP SHA-256: `14c6715f5a578673d60693860a1a7550a1de3c33513d308bdc771b288140e70f`. Evidence directory: `change/WA_etfService_Inventory_Reconciliation_2026-12-25/`. Owner installed and synchronized both replacements plus evidence.

| WA-relative path | Original raw SHA-256 immediately before second package | Final raw SHA-256 |
|---|---|---|
| httpdocs/etfActivity.html | c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094 | ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5 |
| install/INSTALL.md | b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8 | 7e0bb915dadf0731470131322c464f881f2c3a907b3cb33954e475b86afc0a4e |

Important: the earlier FR-01/FR-02 installer final hash is now the second package's ORIGINAL hash. The current cumulative installer must match the second package final, not the superseded earlier final. Use the manifest for exact comparison, and verify the historical installer content is retained. The earlier package's other verified source hashes are unchanged expectations. Reconcile Git LF vs installed CRLF only with demonstrated exact transformations.

Inspect the second package's VERIFICATION.md, both per-file verification reports, both complete unified diffs, ORIGINAL_SHA256SUMS.txt, FINAL_SHA256SUMS.txt, PACKAGE_SHA256SUMS.txt, inventory.test.cjs, structure.py, inventory.test.log and structure.log. Developer reports 14 archive members (manifest self-excluded from its own checksums), 2/2 exact original/final comparisons and patch reconstruction, no unexplained differences. These are developer claims to independently evaluate. Do not claim to verify archive bytes if ZIP unavailable; independently verify available installed bytes and manifest entries. The Drive evidence directory and updated Inventory and installer entries were located at issuance; the coordinator did not rehash raw bytes in preparing this brief.

## 4. Inventory Reconciliation — approved functional outcome

Earlier production behavior (November 29, 2bc3def; unchanged through main 904fc71 and fc3b2ce according to developer comparisons) allowed some priced dollar subtotals against full inventory cost when other prices were missing. December 23 etfService introduced all-priced gating. December 24 CD-04-INV-01 attempted partial totals; this created a misleading accounting presentation because value less cost did not equal displayed change. The owner explicitly selected Option A on December 25, superseding the December 24 partial-total rule. This is NOT a whole-file rollback to production. Verify the documented history if accessible and distinguish original, December 24, and final bytes.

Approved rule:
- Preserve every holding and its recorded inventory cost; leave individual priced rows and unpriced N/A values visible.
- For a complete category or grand-total scope, numerical market value, increase/decrease (value minus cost) and percent change (change divided by cost) must reconcile to the displayed currency precision. Zero cost makes percent N/A; zero market value is a valid valuation, not missing data.
- If even one included holding has unavailable or invalid valuation, show N/A for that scope's total value, Inc/Dec and percentage; retain the full recorded cost. An unaffected complete category still shows its correct numerical subtotal. Never silently treat missing quotes as zero or use partial valuation as full inventory.
- Round the cost and value to displayed cents before deriving the aggregate change and percentage; grand raw sums remain independent of rounded category/individual rows. Small differences from earlier independently rounded sums are intentional. Unknown performance receives neutral styling.
- Neutral explanation: unavailable prices may result from discontinued securities, provider limits or temporary data issues; do not infer cause from null alone. A provider partial warning with successful fallback and otherwise complete quotes must not by itself suppress valid totals.
- No changes to trades, cost basis, transaction numbers, backend provider requests, credential rules, authorization, schema, other reports, controls, navigation, CSS or print layout. No new provider or DB request. Do not add tests that deliberately consume user quotas.

Independently inspect every hunk of loadInventory, finite numeric contract, formatter and displayed-cent calculations; route's actual inventory JSON contract (numeric values/null for missing), existing fetchWithAuth, grouping and escaping, empty/error handling, refresh behavior, print and other affected dependencies. Confirm exact original/final comparison covers the entire source, not only the function. Developer structural counts: 316 markup events, 48 IDs, 35 handlers, 30 named functions (all unchanged); CSS and scripts outside loadInventory identical. Verify independently and account for any deviations. Ordinary installer documentation does not require operational structural/regression tests but must have exact content and comparison verification.

Review or run in scratch the existing 18-case actual-inline-script synthetic DOM/HTTP test suite; supplement only for specific gaps. Coverage includes all-priced, one/multiple/all missing, missing order independence, unaffected complete categories, malformed/null inputs, zero value/cost, fractional cents, provider partial flag/full fallback, neutral warnings, empty/error, refresh and print invocation. Use exact originals reconstructed from verified patch or backups, not unrelated November 29 file. For supplied reruns set WA_INVFINAL_ROOT and WA_INVFINAL_ORIGINAL to disposable copies at exact WA-relative paths; see VERIFICATION.md for commands. No test should run against real WA services. Document actual tests separately from developer logs. Browser launch in Step B was unavailable; print stub was not actual browser layout.

## 5. Owner-accepted Step D evidence (do not repeat)

The owner installed/synchronized the package, created a test-only China category/holdings for eg and confirmed the read-only postcheck on wapps_test_v2 for KCAI: BUY 30 shares on 2026-04-15 at $32.65, inventory cost $979.50, UserEtfActivityID=10, SequenceID=10. The SQL UI had previously reported a commands-out-of-sync housekeeping error; the verified record exists. Do not rerun the insertion or alter test records.

The owner supplied a real localhost printed PDF titled ETF Activity.pdf on December 25 at 3:25 PM and formally accepted the results. Its data (test fixtures only):

| Scope | Recorded cost | Market value | Inc / Dec | % Change |
|---|---:|---:|---:|---:|
| China (five holdings; KCAI unpriced) | $4,920.81 | N/A | N/A | N/A |
| MagSeven (five fully priced holdings) | $9,350.71 | $9,340.64 | -$10.07 | -0.11% |
| Grand Total (both categories) | $14,271.52 | N/A | N/A | N/A |

KCAI row shows 30 shares, $32.65 avg cost, $979.50 recorded cost and N/A price/value/change/percentage. Four other China rows display valid price and change. The warning identifies possible discontinued security, provider limits or temporary issue and states affected totals remain N/A until all valuations valid. Fully priced MagSeven subtotal reconciles exactly ($9340.64 - $9350.71 = -$10.07, -0.11% rounded). Fully priced grand total covered in offline fixture, not in this actual mixed-price PDF.

- INV-A PASS for fully priced category; fully priced grand total supported by isolated fixture.
- INV-B PASS for mixed-price category and incomplete grand total with full cost.
- INV-C PASS for printed content, including explanatory notice. PDF page 2 contains only browser header/footer; no missing inventory data. Pagination observation accepted/deferred for this correction; no evidence whether pre-existing, no claim of perfect layout.
- Developer Step B 18/18 isolated tests reported PASS. Do not represent as real-browser or your own execution unless independently run. The PDF is owner-provided evidence inspected by coordinator, not necessarily present in Drive; if not accessible, state reliance on the recorded evidence rather than requiring a repeat live print.

The later China fixture does not extend the previously approved eg selective production import (11 business records plus required sequence state). No new migration, cleanup, or copying test credentials is approved.

## 6. Preserve accepted results and review conditions

Retain Phase 1/2, D01–D07, UI-03, inventory-symbols endpoint, CD-01–CD-07, ST-01–ST-03 and all earlier independent reports/limitations. CD-03 actual snapshot correction plus 14-record cleanup, CD-05 cache, CD-06 inactive-provider removal/security remain accepted. CD-04 historical tests retained but its partial-total rule is expressly superseded by Option A and the new INV acceptance.

FC-01 actual bounded MariaDB 12.3.4 concurrency (snapshot isolation ON, REPEATABLE-READ; pool 1 and 5): 148 successful HTTP, 12 deliberate negative cases, zero unexpected failures, 48 actual pool-5 snapshot retries across A–C, observed unique committed IDs and rollback/holdings integrity. Preserve Codex's reduced-schema caveat (fixture unique constraint differed from actual dump; use distinct transactions under actual schema). 16/16 modeled sale tests are separate from real DB results. FC-02 actual browser bounded cache/session tests and 25/25 synthetic Compare suite remain accepted, including incomplete responses not cached, same-tab cleanup and cross-tab logout/reload. Do not repeat actual provider calls or full stress/regression tests absent a clearly identified regression risk.

Prior production schema preparation accepted; do not rerun. Preserve selective import, entitlement and rollback rehearsal outcomes and conditions: fresh verified backup; correct DB/user/identity and environment; collision and sequence preflight; quiescence; exact postchecks and guarded rollback; no test credentials or whole-dump replacement; Premium activation separately authorized only following verified corrected production code (retain current entitlement until then). Lower-membership live denial remains deferred. Preserve prior browser/cache/quota limitations and outstanding release conditions. One Tree, GitHub privacy (owner deferred), WA tracking/plans, broader standards and native apps are out of scope.

## 7. Required report — enhanced Standard #1

Provide a standalone report identifying reviewer, date, candidate and exact source reviewed; explain independently whether the Option A correction is CLOSED, CONDITIONAL or OPEN, plus any outstanding FR-01/FR-02 assessment. Recommendation PASS / PASS WITH CONDITIONS / HOLD with rationale, evidence and severity of any new material blocker. Include the following five-level table with individual status, evidence and scope:

1. Authoritative original identity, complete original-to-final unified comparison, every changed line/hunk explained, exact forward/reverse reconstruction where feasible, zero unexplained differences.
2. HTML/CSS/JS structural and dependency comparisons; preserved controls, formatting, interfaces, callers and behavior.
3. Functional/security/accounting impact and preservation; explain deliberate supersession of CD-04 partial totals and cent rounding, not unrelated changes.
4. Independent functional/regression evidence; distinguish reviewer-executed checks, developer synthetic tests, owner real-browser/print evidence and prior independent actual MariaDB results. Document environment, commands, cases and limitations; use N/A with reasons for documentation-only operational tests.
5. Exact installed and accessible package/manifest checksums; state archive availability and any normalization or unavailable artifacts; do not claim unexecuted checks. Identify installer cumulative chain and report whether earlier reviewed source is unchanged.

Make the report sufficient to reconcile both reviewers' conclusions without duplicative tests. Preserve all prior findings/dispositions and list remaining release gates. Confirm scope of changes (or no changes) and cleanup.

Save only your own new report in review/ (use actual completion date if later):
- WA_etfService_Claude_FC03_Inventory_Supplement_Independent_Engineering_Review_2026-12-25.md
- WA_etfService_Codex_FC03_Inventory_Supplement_Independent_Engineering_Review_2026-12-25.md

Do not overwrite any previous report. If Claude's FR-01/FR-02 review is still outstanding, incorporate its independent disposition into the new report, referencing the earlier FC-03 instructions. If output-file write is unavailable, deliver report for manual installation instead.

## 8. Stop after reporting

Coordinator reconciles the two independent reports and owner acceptance. FC-04: separate owner-approved commit/push of exact candidate to etfService and confirm intended Render staging service wapps-stage6-test is Live on that exact commit, correct database wapps_test_v2, environment and browser-delivered source; targeted checks only. Inspect Git release manifest to exclude owner _COPY backups (especially HTML in static web root), diagnostics, secrets and unintended files, and ensure review evidence is preserved without introducing publication risk. No change to GitHub visibility. FC-05: consolidated acceptance and explicit release conditions. Production migration/release, merge into main, code deployment, selective eg import and Premium entitlement activation remain separate owner-authorized decisions. The review grants no authority to perform them.
