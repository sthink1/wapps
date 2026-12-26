# Wonderful Apps: etfService Final Independent Engineering Review (Claude)

**Review date:** December 24, 2026
**Reviewer:** Claude (Anthropic AI, model claude-sonnet-5-6), author of the December 22 report and addendum. This reviewer proposed, but did not implement, the corrections.
**Candidate:** commit `a47f4ea` as represented by the files in Google Drive `WonderfulAppsRender`. Git identity is owner-reported; I did not verify that Drive equals GitHub.

## 1. Recommendation: PASS WITH CONDITIONS

The December 22 blockers are closed in my tests. One new defect, introduced by the correction, should be fixed before release.

**Condition 1 (before release): correct FR-01, or accept it in writing.**

This recommendation does not authorize a commit, merge, deployment, SQL execution or activation.

## 2. New finding FR-01 (Medium): simultaneous ETF sales can fail with HTTP 500

**Where.** `routes/etf.js`, `/activity/sell` (from line 856). The route still uses `withTransaction` (line 873). It reads purchase and sale totals (lines 885 and 891), then updates the shared transaction-number row through `getNextUserSpecificID` (line 901).

**Cause (confirmed).** With `innodb_snapshot_isolation=ON`, if another transaction changes that row after the first read, the update fails with `ER_CHECKREAD`. All 35 database errors captured were `ER_CHECKREAD` on `INSERT INTO UserSequenceT`.

| Stimulus (same user, different symbols, pool 5) | 4 sales at once, 5 rounds | Sale pairs, 20 rounds |
|---|---|---|
| Candidate, isolation ON | 5 x 200, **15 x 500** | 20 x 200, **20 x 500** |
| Candidate, isolation OFF | 20 x 200 | 40 x 200 |
| Previous commit `fc3b2ce`, isolation ON | 20 x 200 | 40 x 200 |
| Scratch trial: sale route on `withSnapshotRetryTransaction` | 20 x 200 | 40 x 200 |

One sale plus one purchase of different symbols, five rounds: 5 of 10 requests returned 500. Concurrent purchases and same-symbol sales did not fail. With pool size 1 requests run one at a time and did not fail.

**Impact.** A failed sale is not recorded (4 sales test: 5 rows for 5 successes), and the user must enter it again. No duplicate numbers or over-sale was seen. One person rarely submits two such requests at the same instant, hence Medium. Your CD-03 work reported this same error on MariaDB 12.3.4 with isolation ON; I did not check the production setting.

**Correction.** Run the sale transaction through `withSnapshotRetryTransaction` (`utils.js` line 55). Its callback does database work only. The trial above changed only that call, in a scratch copy.

**Retest.** Repeat the table's stimulus, plus a same-symbol over-sale, on MariaDB with isolation ON. Expect no 500, unique numbers and no negative holdings.

CD-02 tested simultaneous sales and CD-01 tested the allocator, but I found no test in CD-07 of simultaneous sales of different symbols.

## 3. Finding closure

| Claude / Codex ID | Disposition | Independent evidence |
|---|---|---|
| F-01 / ETF-IR-001 pool deadlock | **CLOSED** | Pools 1 and 5, 20 concurrent: Compare, Inventory and symbol-add all completed; rejected key recorded `REAUTH_REQUIRED`; database usable afterwards. Outage: all 200. A late rejection did not invalidate a replaced key. At most 3 provider calls in flight for 16 symbols |
| F-02 / ETF-IR-002 partial data | **CLOSED** | One symbol with Finnhub 403, 429 or 500: all rows kept, fallback price, marked partial. Tiingo 403 or 429: all rows kept, marked partial, refetched next time. Both denied: 200 with warning. Rejected key: still 422 |
| F-03 / ETF-IR-003 messages | **CLOSED** | Compare showed safe text for 409, 422, 424, 429. A 503 still shows the number (information only) |
| F-04 / ETF-IR-004 key removal | **CLOSED** | Inactive provider: other actions refused; own key removed; other users' keys kept |
| F-05 / ETF-IR-005 activation window | **CONDITIONAL** (sequencing) | Unchanged; follow the order in section 6 |
| F-06 / ETF-IR-006 editor setting | **CLOSED** | Matches `main` |
| ETF-IR-007 documentation | **CLOSED** for the changed entitlement and branch passages | Difference check only |
| F-07 quota | **Accepted residual** | Complete result reused without calls; incomplete results are refetched, which spends the user's quota |
| P-01 sequence allocation | **Deadlock CLOSED**; see FR-01 | Pools 1 and 5: ETF purchases, activities, weight creation and income-budget creation had no hangs or duplicates. Ten concurrent sales of about 30 from 100 shares: 3 succeeded, 7 refused |
| CD-04 Inventory totals | **Passed** | Mixed, fully unpriced and fully priced data: values and percentages use priced holdings only; cost includes all; note shown |
| M-01 / ETF-SQL-001 sequence row | **CLOSED** | Next purchase after import was number 6 |
| M-02 fixed IDs | **Accepted with guard** | Collision refused; run a fresh preflight |
| M-03 / ETF-SQL-002 rollback | **CLOSED** | Both guarded reversals rehearsed |
| ETF-IR-008 missing scripts | **CLOSED** for loose SQL | ZIP archives not verified |
| O-01 public repository | Owner decision recorded | Visibility decision deferred |

Compare page: a complete result was reused, a partial one was not cached, and a late response after a category change was not drawn. After a token change in the same tab, a load made no request but old rows stayed on screen; a change from another tab triggers a reload in code (information only).

## 4. Migration and rollback: rehearsal passed

| Check | Result |
|---|---|
| Preflight and import | Committed 1 category, 5 symbols, 5 transactions, 1 sequence row; no credentials |
| Duplicate import; wrong name; wrong database; existing sequence; ID collision | Refused; no change |
| Forced failure at symbol, transaction or sequence insert | Nothing left behind |
| Clean reversal; repeat | Removed exactly the imported rows; repeat refused |
| Reversal after new purchase, edited rows, advanced sequence or extra category | Refused; no change |
| Entitlement forward, rerun, reverse, repeat, changed row | One change forward and one back; all others refused |

Conditions for execution: separate approval, verified backup, fresh preflight, application writes paused for reversal, and each guarded block run as one batch. Do not rerun the schema script. phpMyAdmin behavior was not tested.

## 5. Standard #1 (B.1)

| Level | Result |
|---|---|
| 1. Source comparison | Code paths compared with `fc3b2ce`; documentation checked for changed passages. No byte-for-byte reverse reconstruction |
| 2. Structural | No route, function, HTML id or inline handler removed in the ten changed code files |
| 3. Functional impact | **One open item: FR-01** |
| 4. Independent testing | Targeted offline tests in this report |
| 5. Final artifacts | All 15 corrected paths and 3 new private SQL files match CD-07 SHA-256; December 23 manifest originals match `fc3b2ce` for 13 of 14 paths (`.vscode/settings.json` was restored to `main`) |

| Drive file | SHA-256 |
|---|---|
| `.vscode/settings.json` | `f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec` |
| `CLAUDE.md` | `f83ef9b3f96abcfa08450d3224dca1f5312177bae06b7796dba0143d9f81c6fd` |
| `dbConnection.js` | `461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60` |
| `httpdocs/etfActivity.html` | `c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094` |
| `httpdocs/etfCompare.html` | `987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94` |
| `httpdocs/js/etfService.js` | `bc6e66cc10596e72ced82bebfff23b5d8e1989eef33a80ee60befcf79bbdbf46` |
| `install/INSTALL.md` | `93fbc2837bfa9b4bebd0de0c380ef49175f82f93c028ecac510001b0e3ab10da` |
| `README.md` | `0f02d85c47395b7f5856fde1c691dbb6856068f1e4525bc82626def5f71a6b5e` |
| `routes/activities.js` | `b16bd969fdb238229fb7b6de972fdc2da0cf6663803d4145c50383b91e5691fa` |
| `routes/budget.js` | `ef62e84b09750207112ab580949e5d76ddfd4fb3ad844c69279c2acceaf5cdaf` |
| `routes/etf.js` | `ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688` |
| `routes/weights.js` | `f1d60708292e0e796f3795b4322b6b86a71d9a97db0f7afd1bf5dcc95a9b137a` |
| `services/etfCredentials.js` | `ef785e0ed5a6ad5e9cdbad801cc305efb3a4336775a8c9e80a6e9039044f1217` |
| `TechSummary.md` | `e104b945636302e74490adf242f44b54e0107141ce6a99a917b472344ac602aa` |
| `utils.js` | `cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556` |
| `sql/etfService_eg_production_records.sql` | `7574422fcc0d153801ff921d11f48d06b35f88517f2174de48a7e3eb9bf15a97` |
| `sql/etfService_eg_production_records_rollback.sql` | `acb12b899b15d853e0155fdc8bf09d2c3f374311b41c944210ee6e4972571ff7` |
| `sql/etfService_production_entitlement_rollback.sql` | `93dd762e345446defc881eded016628d605d5151b81dcd7f038a49dd86c625e6` |
| `sql/etfServicePhase2_production_schema.sql` | `257d7de0e66c1621a8afebcbae2e15b90f99b6e1e4199a73e5bb429c9a548dea` |
| `sql/etfServicePhase2_production_entitlement.sql` | `5c2273f4f4655af8f366c83ad1912227f57a6b344ef1a17d5f8a89c16b9ff2f1` |

## 6. Next actions

1. Approve and apply the FR-01 correction, retest it, and have it reviewed.
2. Confirm the exact corrected commit is Live on `wapps-stage6-test`, with focused checks.
3. With separate authorization: back up, confirm the production encryption key and database, deploy while the old entitlement remains, and verify.
4. If approved, run the records import, then activate entitlement as a separate step.
5. To reverse activation, run the entitlement reversal **before** redeploying old code.

## 7. Method, authority and limits

**Fixture.** Scratch copy of `fc3b2ce` overlaid with the Drive files. MariaDB 10.11.14 (production reported 12.3.4), networking disabled, snapshot isolation forced ON except where stated. Table structure from the production dump with all data inserts removed, plus the new tables; synthetic users, keys and rows. Provider calls stubbed; a simulated trading day (December 23) was used for provider tests. Authentication and logger stubbed; `getNextUserSpecificID` taken from the candidate. Page tests used jsdom 24, not a real browser. The SQL used synthetic user rows matching its identity guards.

**Authority.** The review brief dated December 24; production and development standards as consulted on December 22 (Core v1.0, Detailed v0.4.1, Decision Register, Delivery Process v1.2 B.1), not re-read today. `CLAUDE.md`, `TechSummary.md` and `README.md` were checked by difference. CD-07 was searched for the relevant evidence; the Codex reports were checked at finding and recommendation level. I found no disagreement with Codex's original findings.

**Not done.** Developer test scripts and per-file verification reports were not inspected or run. No ZIP check, print-layout check, real browser, live provider, Render, hosted database or GitHub access today. Unchanged files are assumed equal to `fc3b2ce`, obtained from GitHub during the December 22 review. Git history was not scanned for secrets. Entitlement gates and usage tracking were not exercised.

The only Drive write is this report. Earlier accepted results and deferred findings are preserved.
