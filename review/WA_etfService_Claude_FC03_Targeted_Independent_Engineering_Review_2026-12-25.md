# Wonderful Apps: etfService FC-03 Targeted Independent Engineering Review (Claude)

**Date:** December 25, 2026
**Reviewer:** Claude (Anthropic AI, model claude-sonnet-5-6), who raised FR-01 and suggested the retry-helper correction in the December 24 review, and did not write or install it.
**Candidate:** the three December 25 files installed over `etfService` `a47f4ea`, as synchronized to Drive. No commit SHA exists for them yet.

## 1. Disposition

| Item | Result | Severity before correction |
|---|---|---|
| **FR-01** simultaneous sales returning HTTP 500 | **CLOSED** | Medium |
| **FR-02** Compare page keeping prior-session data | **CLOSED** | Low (information item on December 24) |

**Recommendation: PASS WITH CONDITIONS.** I found no new material blocker in this scope. My December 24 condition is met. The conditions in section 6 are release gates, not code defects. This does not authorize any commit, deployment, production SQL, entitlement activation or merge to `main`.

## 2. FR-01

**Change.** The sale route now uses the existing `withSnapshotRetryTransaction` (import, one call, one comment). The callback body is unchanged: ownership check with symbol lock, fresh holdings check, number allocation and insert use one connection. It sends no response and has no outside side effect. The purchase route and helper are unchanged.

**Retry rules (inspected).** Up to 4 attempts, only for `ER_CHECKREAD` raised in the callback, only after a successful rollback, with the connection released before waiting. A failed begin or commit is not replayed. A failed rollback destroys the connection.

**My own test** (MariaDB 10.11.14, snapshot isolation ON, REPEATABLE-READ, same user):

| Case | Pool 1 | Pool 5 | Previous `a47f4ea`, pool 5 |
|---|---|---|---|
| 4 different-symbol sales x 5 | 20 x 200 | 20 x 200, 15 retries | 5 x 200, 15 x 500 |
| 2 different-symbol sales x 20 | 40 x 200 | 40 x 200, 20 retries | 21 x 200, 19 x 500 |
| Sale plus purchase x 5 | 10 x 200 | 10 x 200, 5 retries | 6 x 200, 4 x 500 |
| Same symbol, sell about 7 twice from 10 | 200 + 400, 3 left | 200 + 400, 3 left | not compared |

- No duplicate numbers; the sequence matched the highest number after each of the first three cases.
- Another user's symbol, a negative quantity and an oversale returned 400 with no write.
- A forced insert failure returned 500 and rolled back; the next sale succeeded.
- A forced permanent conflict stopped after 4 attempts with 500 and no write.
- 6, 8, 12 and 20 simultaneous different-symbol sales (pool 5) all returned 200.

**Codex FC-01** reports MariaDB 12.3.4 results consistent with mine. I saw only the summary in the review brief; I found no detailed execution report in Drive.

**Residual (information).** Under contention beyond these tests the bounded retries could run out, giving a clean 500. Other error codes, including deadlock, are not retried.

## 3. FR-02

**Change (inspected).** A one-way latch invalidates the page on a token or logout mismatch, a server 401, a storage event or page departure. It clears tables, cache, category choices, selections, allocation totals, summary and highlighting, closes both windows and disables Invest. Loads, late responses, sorting, row changes, allocation, summary, copy and print are guarded. The server returns 401 for expired or revoked sessions, so the 401 path covers them.

**My own test** (jsdom 24, synthetic responses; not a real browser):

| Case | Result |
|---|---|
| Logout flag; token change; focus; visibility; before-print; storage event; page hide; 401; print button | Populated page cleared in every case |
| Old token restored, then every action | Stayed cleared; no request, print or copy |
| Late Compare, inventory (first and cached load) and category responses | Nothing redrawn |
| Valid session: reload, then rows 25, 5, 25 | One Compare request; data retained |
| Partial result loaded twice | Two requests (not cached); warning shown |
| 403 response | Page not invalidated; error shown |
| Previous page, token change | Old rows stayed (confirms the original gap) |

Owner browser evidence FC-02-A to D is accepted as reported; I did not repeat it. A real delayed response and an account switch were not separately exercised in a browser.

**Residual (information).** An idle same-tab change is noticed only at the next action, focus, visibility or print event. Already printed, copied or opened summaries cannot be withdrawn. By inspection, opening the page with no token now leaves it silently empty, without the former "Could not load categories" alert.

## 4. Standard #1, B.1

| Level | Result |
|---|---|
| 1. Source comparison | Passed. My December 24 downloads match the stated original SHA-256 values, so I compared exact originals directly. Code hunks are all within FR-01 or FR-02. `INSTALL.md` adds a section and keeps the earlier file byte-for-byte. Zero unexplained differences |
| 2. Structure | Passed. CSS identical; no id, tag, function or ETF URL removed. Three functions added; the Print Report handler now calls `printReport()`. Documentation: not applicable |
| 3. Functional and security impact | Passed within scope. No route, SQL, schema, calculation, TTL or provider-call policy change |
| 4. Independent testing | My tests above. I also ran the developer's fixtures: 41 of 41 passed (16 sales, 25 Compare; these are models, not MariaDB or a browser). Syntax of the changed route was confirmed by loading it |
| 5. Exact files | Three final and two dependency SHA-256 values match the brief. The delivery ZIP and package manifest were not checked |

| File | Final SHA-256 |
|---|---|
| `routes/etf.js` | `5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1` |
| `httpdocs/etfCompare.html` | `a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084` |
| `install/INSTALL.md` | `b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8` |
| `utils.js` (unchanged) | `cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556` |
| `dbConnection.js` (unchanged) | `461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60` |

## 5. Preserved results

Earlier accepted results, the December 24 closures (F-01 to F-04, F-06, P-01, M-01, M-03), the SQL rehearsals and deferred decisions are unchanged and were not retested. F-05 remains a release sequencing condition. The December 24 limits on those results still apply.

## 6. Remaining conditions for release

1. **FC-04:** with your approval, commit exactly these bytes, confirm the new commit is Live on staging with the test database, and run focused sale and Compare checks.
2. **FC-05:** record consolidated acceptance, including reconciliation with the Codex FC-03 result.
3. Separately authorize the production release, then: verified backup; confirmed production database and encryption key; fresh preflight for collisions, identity and sequence; writes paused as the scripts require. Do not rerun the schema script.
4. Deploy and verify before entitlement activation. To reverse activation, run the entitlement rollback before redeploying old code.
5. Carry forward the deferred lower-membership live denial check, quota and browser limits, and your public-repository decision.

## 7. Method and compliance

Root `README.md` Section 0, Core Standards v1.0 (CS-02, 06, 07) and Delivery Process v1.2 B.1 were consulted from Drive today. Detailed Standards v0.4.1, the Decision Register, `CLAUDE.md` and `TechSummary.md` were not re-read. The database held table structure from the test dump with all data inserts removed, plus provider rows and synthetic users. Authentication was stubbed and provider calls disabled. The scratch database was removed. No GitHub, Render, hosted database or provider access was used in this review; a prior scratch copy supplied unchanged files. No live data was changed. The only Drive write is this report.
