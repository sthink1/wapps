# Standard #1 — Inventory subtotal correction (CD-04-INV-01)

## Authority
Authoritative active Google Drive WonderfulAppsRender. Reconfirmed exact SHA-256 for both originals and root README (0f02d85c47395b7f5856fde1c691dbb6856068f1e4525bc82626def5f71a6b5e) against previously read copies. Consulted Core v1.0, Detailed v0.4.1, Decision Register v1.0 and WA_File_Development_and_Delivery_Process.md v1.2 §B.1; reviewed exact current HTML and already installed routes/etf.js inventory route. No change to backend or other files. Owner-approved Step A. No unrelated standards audit.

| Verification | Result |
|---|---|
| Exact original source checksum and complete diff | PASS — 2/2 revised files, including documentation |
| Exact forward/reverse reconstruction | PASS — 2/2 |
| Structural comparison HTML, CSS, embedded JavaScript | PASS — 1/1 operational file; outside the authorized function byte-identical |
| Functional impact examination | Completed — 1/1, note and subtotal calculations only |
| Independent isolated actual-script tests | PASS — 12/12 |
| Real browser/print/live database acceptance | Pending Step D |
| Unexplained differences | 0 |

## Test environment and limitations
Node v24.24.0, node:test, VM executes actual inline JavaScript from original and candidate, including window.onload and loadInventory, using stub DOM, synthetic category/holdings JSON and fake in-memory fetch. Asserts generated report markup/cell text, unchanged requests, original normal/error equivalence, all price combinations and refresh. No production, DB, provider/API or credential calls. No real-browser claim: attempted Playwright Chromium startup failed because /usr/lib/chromium/chromium is absent. Tests switched to isolated source execution; browser and print preview are owner acceptance items. No user financial records or tokens are included in test fixtures.

Rerun from isolated extracted package by supplying root paths to exact candidate and exact original owner backups:
```powershell
$env:WA_INVTOTAL_ROOT = 'C:\path\to\extracted'
$env:WA_INVTOTAL_ORIGINAL = 'C:\path\to\exact-original-backups'
node --test "$env:WA_INVTOTAL_ROOT/change/WA_etfService_CD04_INV01_Inventory_Totals_Correction_2026-12-24/inventory.test.cjs"
```
Original backup directory must include httpdocs/etfActivity.html at its exact relative path. Actual test output included. The test runs offline and needs Node only.

Prior accepted results preserved: CD-01, CD-02, CD-03 (including cleanup), Phase 1/2, comparison/ETF UI, staging. CD-04-A normal live comparison passed. CD-04-B live report returned holding-level N/A appropriately but subtotal defect requires acceptance of this correction. CD-05–07 and reviewer closure remain pending. No production changes or branch modifications authorized.

Exact delivery files and the complete package are covered by SHA manifests and must be re-extracted and verified before delivery. No originals included.
