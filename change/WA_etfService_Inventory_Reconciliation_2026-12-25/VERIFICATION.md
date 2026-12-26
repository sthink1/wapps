# WA etfService — Inventory reconciliation, Step B consolidated verification

December 25, 2026. Owner approved Option A after reviewing original KCAI mixed-price development report and identifying the mismatch between full cost and incomplete value/change in December 24 CD-04-INV-01. The original production file (November 29, 2bc3def) was unchanged through main 904fc71 and fc3b2ce; December 23 introduced all-priced gating, December 24 changed to partial valuation with full cost. Current correction reconciles complete totals only and avoids misleading partial amounts. Do not replace the file with the unmodified production version.

Authority: active My Drive/WonderfulAppsRender; last reported etfService commit a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40, FR-01/FR-02 overlay already installed and synchronized. Raw current Drive files freshly downloaded read-only, exact hashes matched prior evidence (2/2). Consulted authoritative root README mandatory Section 0, approved Core v1.0, Detailed v0.4.1, Decision Register v1.0, delivery process v1.2 Section B.1, CLAUDE.md, TechSummary.md, prior CD-04 evidence and FR-01/FR-02 installer, and inspected exact affected sources. Applicable CS-01/02/06/07/12, WA-PRESERVE-001, WA-FORMAT-001, WA-API-001/002, WA-FRONT-001, WA-DATA-001, WA-REVIEW-001, D14. No changes to standards, policies, other source, data or infrastructure. Current Drive raw originals and final delivery checksums below/manifest; no assumption of actual local or Render bytes without owner acceptance.

## Enhanced Standard #1

| Verification level | Actual result |
|---|---|
| 1. Authoritative original identity and complete original-to-final source comparison | PASS — 2/2 including supporting documentation; original/final raw SHA and exact forward/reverse patch reconstruction verified |
| 2. HTML/CSS/JS structural and dependency comparisons | PASS — 1/1 operational; 316 markup events, 48 IDs, 35 handlers, 30 functions, CSS/scripts unchanged; exact scope outside loadInventory; syntax pass. Documentation N/A with exact suffix/content verification |
| 3. Functional impact examination | PASS — 1/1 operational; full-cost/complete-value gating, cent reconciliation, neutral incomplete-price explanation, unchanged row and normal controls, endpoint/request/auth unchanged. Documentation scope reviewed |
| 4. Independent isolated function/regression tests | PASS — 18/18 test cases; actual complete inline script, mock DOM/HTTP JSON, print invocation stub; no actual provider, database or WA service accessed. Real browser/print preview pending Step D |
| 5. Exact packaged final file verification | PASS — extracted candidate re-tested; all member hashes verified against manifest except manifest itself; original/final manifests and separate verification reports included |
| Unexplained differences | Zero |

Per-file detailed reports account for every hunk. Raw exact SHA-256 and structural evidence in manifests and logs. The approved accounting identity is value minus cost equals Inc/Dec, and percent = change / cost, for complete valuations at the displayed precision. At rounding boundaries subtotal/grand change or percentage may differ from the December 24 raw-sum result; this intentional decision ensures displayed per-line reconciliation. Grand raw sums still use actual values, not rounded category subtotals. Individual rows unaffected; no cost basis or transaction is altered. No quote for a delisted security is inferred, nor is a missing quote treated as zero. Unknown aggregate values use neutral styling. Prior accepted print CSS preserved.

## Tests and limits

Node v24.24.0 actual inline JS from exact final and baseline in VM with mock DOM, synthetic category/holdings payloads and fetch stubs. Actual window.onload, loadInventory, refresh and unchanged Print control invocation. 18/18 cases passed: all-priced cent amounts exact original equivalence; one/multiple/all missing; historical mixed-quote fixture generic symbols; missing order independence; unaffected complete category; malformed quote fields; zero cost and zero market value; fractional-cent rounding; provider partial flag with complete fallback; neutral warning without flag; empty/error; refresh; print no requests. Actual CSS (including @media print) unchanged. Attempted Playwright Chromium launch failed because /usr/lib/chromium/chromium missing. No real browser or PDF print claim. Owner uses local localhost only, no quota exhaustion/extra test trades, real browser and print preview pending.

Re-run using a separate scratch copy of extracted package and exact original backups:
```powershell
$env:WA_INVFINAL_ROOT = 'C:\path\to\extracted'
$env:WA_INVFINAL_ORIGINAL = 'C:\path\to\exact-original-backups'
node --test "$env:WA_INVFINAL_ROOT/change/WA_etfService_Inventory_Reconciliation_2026-12-25/inventory.test.cjs"
python "$env:WA_INVFINAL_ROOT/change/WA_etfService_Inventory_Reconciliation_2026-12-25/structure.py"
```
The structure script uses Python stdlib, Git apply --no-index in disposable temp directories and node --check. It does not alter source or a Git repository. Owner backups must have original WA-relative paths. The package does not include originals, dumps, secrets, or unrelated files.

## Preservation and release status

Preserve Phase 1/2, D01–D07, UI, CD-01 through CD-07, ST-01–ST-03, FC-01 actual MariaDB bounded result, FC-02 live/automated bounded results, prior independent reports and SQL rehearsal outcomes as historical evidence at their tested versions. CD-04-INV-01 mixed subtotal policy is superseded, not an unexplained regression; recheck only Inventory in Step D. Other operational files including FR-01/02 unchanged. FC-03 review remains separate; add targeted assessment of this correction before FC-04 commit/staging and FC-05. No production release, merge, migration, live entitlement change, record cleanup, GitHub privacy, One Tree or WA plan change authorized.

Owner manually installs/synchronizes two listed files and new evidence directory only; no direct write to authoritative sources, Git, DB or Render by preparer. See install/INSTALL.md rollback instructions.
