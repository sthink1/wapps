# Consolidated Standard #1 — CD-03 (2026-12-24)

## Authority
Root README (SHA-256 0f02d85c47395b7f5856fde1c691dbb6856068f1e4525bc82626def5f71a6b5e), approved Core, Detailed and Decision Register, delivery v1.2 §B.1 (SHA-256 039193efc973503468d7589f35121c8fea97aa86017702f9271642663326bb37), and exact current Drive originals. Existing branch etfService; fc3b2ce plus installed December 23 candidate. Previous acceptance evidence retained.

## Diagnostic scope
Owner real CD-03 returned ER_CHECKREAD / 1020 / HY000 on concurrent activity creation; MariaDB reported REPEATABLE-READ and innodb_snapshot_isolation ON. The correction targets that error at the selected callback boundary; no assumption that retry eliminates all possible conflicts. No server-wide isolation or DB settings changed.

| Level | Result |
|---|---|
| Complete exact comparison/reconstruction | PASS — 4/4 revised files, including documentation |
| Structural source review | PASS — 3/3 JS; original route registries identical |
| Functional impact examination | Completed — 3/3 JS; documentation separately reviewed |
| Isolated functional and regression tests | PASS — 28/28 simulated source tests; real database/browser acceptance pending |
| Exact final files and ZIP check | SHA list and extraction/verification required before delivery |
| Unexplained differences | 0 |

## Test environment
Node v24.24.0 scratch runtime; built-in node:test, VM-loaded actual candidate and exact originals, synthetic transaction pool and deterministic simulated timer. Mock SQL/sequence implementation stages changes, commits once, clears on rollback; verifies pool release/discard and retry ordering. Express registration and validators are stubbed; HTTP responses captured from actual route handlers. This validates JavaScript control flow rather than actual MariaDB transaction behavior, authentication, browser behavior or real-time contention. No external API, DB, Render or production connection. No claim of complete live regression.

Run from an isolated extracted package using absolute paths to the candidate and exact original backup directory:
```powershell
$env:WA_RETRY_ROOT = 'C:\path\to\extracted'
$env:WA_RETRY_ORIGINAL = 'C:\path\to\exact-original-backups'
node --test "$env:WA_RETRY_ROOT/change/WA_etfService_CD03_Snapshot_Retry_Correction_2026-12-24/retry.test.cjs"
```
The original backup directory must contain utils.js, routes/weights.js, routes/activities.js at their exact original paths. No originals included in ZIP. Actual log supplied. All three operational files also pass node --check. 

CD-01 (20/20 IDs each at pool limits 1 and 5; rollback and temporary sequence cleanup), CD-02 (sale/oversell and transaction ID checks plus cleanup), and earlier accepted ETF and staging results stand; no duplicate testing requested. CD-03 previously failed, remains open, and is the next real acceptance gate. Previous partial test records must be reconciled only by exact test identity. CD-04 onward plus required reviewer closure remain pending. No merge, deployment or migration authorized.

No changes to auth, membership, ETF provider handling, cache, Budget, database schema, sequence implementation, SQL, service worker, HTML/CSS, production or deployment settings. No general standards audit. Rollback instructions are in install/INSTALL.md.
