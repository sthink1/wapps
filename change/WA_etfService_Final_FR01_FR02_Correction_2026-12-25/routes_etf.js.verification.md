# routes/etf.js — FR-01 verification

**Authorization:** Owner-approved December 25 consolidated Step A; FR-01 only. Original from Drive WonderfulAppsRender, exact CD-07 checksum at a47f4ea. Prior files and approved behavior preserved.

| Artifact | SHA-256 |
|---|---|
| Original | ece85b772a50e00bca1145f337a5fc065ae4918aa1a70dc52fbfae2d2130a688 |
| Final | 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1 |

## Complete source difference accounting

| Original → final hunk | Reason and impact |
|---|---|
| 7–13 → 7–13 | Add the existing exported withSnapshotRetryTransaction to the destructured utils import. All other imports intact. |
| 870–876 → 870–877 | Only POST /activity/sell now calls the opt-in helper; one explanatory comment inserted. Callback preserved verbatim. |

No other lines, whitespace, routes, functions, SQL statements, validation, ownership gates, provider logic or responses change. CRLF retained. Forward and reverse raw unified patch comparisons reconstruct both exact files. Static inventory: 22 route method/path registrations and 15 named functions preserved. The old withTransaction import remains necessary for all other routes.

## Functional impact

The sale callback locks the owned symbol row, checks holdings, allocates the user transaction ID on that same lease, and inserts a sale. The existing helper rolls back and releases before up to three bounded retries after callback-phase ER_CHECKREAD. Full callback replay recomputes holdings and ownership. A DB-only callback returns no HTTP response until commit succeeds. Duplicate and oversale errors still yield the prior HTTP 400; noneligible failures and exhausted retries return prior controlled 500. No replay after failed rollback/uncertain commit. No provider calls, external side effects, new schema or config. Buy retains its previous transaction wrapper. utils.js and dbConnection.js are unchanged (exact CD-07 hashes in VERIFICATION.md).

## Independent functional evidence

Execute sales.test.cjs against exact candidate and baseline plus unchanged dependency copies. Actual evaluated route module, utils.js helper and dbConnection.js allocator; synthetic bounded pool, sequence lock, snapshot version conflict, symbol locks and fault injection. Node 24.24.0, 16/16 tests passed; see sales.log. Modeled pool 1 and 5 each complete 20 four-sale requests, 40 pairs and 10 mixed requests. Original reproduces three failures in modeled simultaneous four-sale batch; corrected completes. Same-symbol oversale, foreign owner, invalid input, normal equivalent SQL/response bodies, staged write rollback, replay rechecking holdings, exhaustion, failed begin, failed rollback and uncertain commit pass. Model cannot simulate real MariaDB timing, engine SQL execution or Express middleware integration. Actual isolated MariaDB rehearsal and local/staging acceptance remain FC-01/03/04; earlier accepted results retained.

**Result:** all feasible package-level checks passed; no unexplained source differences. Do not represent model results as an actual MariaDB run.
