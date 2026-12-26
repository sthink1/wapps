# Wonderful Apps — Final FR-01 / FR-02 Step B verification
**December 25, 2026 — authorized development candidate, not release acceptance**

## Authority and evidence

Owner approved the December 25 consolidated Step A covering FR-01 sale snapshot retry and FR-02 Compare session cleanup only. Active Drive WonderfulAppsRender and existing etfService branch, a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40. Exact raw Drive originals for routes/etf.js, httpdocs/etfCompare.html, install/INSTALL.md freshly retrieved and SHA-256 matched both final reviewers' CD-07 evidence (3/3). No modifications to authoritative source, Git, hosted database, environment or Render. Local worktree access is owner/reviewer-reported, not independently assumed.

Consulted root README, installed Core v1.0, Detailed v0.4.1, Decision Register v1.0, WA_File_Development_and_Delivery_Process.md v1.2 §B.1, CLAUDE.md, TechSummary.md, CD-07 and both final independent reports, and affected sources. Applicable standards: CS-01/02/03/04/05/06/07/08/09/10/11/12; WA-PRESERVE-001, WA-FORMAT-001, WA-DATA-001, WA-API-001/002, WA-AUTH-001, WA-SESSION-001, WA-ERROR-001, WA-FRONT-001, WA-SHARED-001, WA-LOG-001, WA-CACHE-001, WA-ENV-001 and WA-REVIEW-001; D08/D09 retained, D13/D14 owner control. No admin, Family Tree, native, licensing or broader standards changes authorized. Prior branch descriptions and installation instructions are historical checkpoints. Read-only dependencies copied exactly from Drive, not included as replacements:

| Unchanged path | SHA-256 |
|---|---|
| utils.js | cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556 |
| dbConnection.js | 461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60 |

Prior Phase 1/2, D01–D07, UI, CD-01–CD-07, ST-01–ST-03, SQL import/rollback rehearsal and earlier independent closures preserved. No new SQL migration, changes to DB isolation, provider account or key, environment, shared helper, branch, deployment. F-05 release sequencing remains conditional; public Git visibility owner decision recorded, residual quota, D08, One Tree, Stage 6 and plans remain deferred.

## Standard #1 consolidated disposition

| Verification | Result |
|---|---|
| Original SHA-256 vs CD-07 | PASS — 3/3 |
| Complete source comparison and per-file hunk accounting | PASS — 3/3, 2 operational and 1 documentation |
| Exact forward/reverse raw patch reconstruction | PASS — 3/3 both directions |
| HTML/CSS/JS structural comparison | PASS — 2/2 operational; doc suffix/content separately verified |
| Functional impact examination | PASS — 2/2 operational in scope |
| Actual-code isolated sale/model tests | PASS — 16/16 |
| Actual-code isolated Compare/synthetic DOM tests | PASS — 25/25 |
| Syntax checks | PASS — 2/2 (route JS and extracted inline JS) |
| Unexplained source differences | Zero |
| Actual MariaDB and real WA browser acceptance | Pending — no runnable MariaDB or Chromium executable in this host |
| Independent engineering closure of these new changes | Pending FC-03 |

See each separate verification report, unified raw diffs (CRLF preserved), original/final manifests, and test logs. Tests use actual final handlers, not substitute implementations; the environment is a simulation, not actual MySQL, Express, provider or browser runtime. The synthetic DOM does not establish layout, pre-existing PWA operation, browser security or print preview. Node 24.24.0 differs from owner Node 24.22.1. No actual token, personal data, real provider or production/test DB contacted.

## Targeted execution and rerun

From a safe separate scratch directory, with exact original files and unchanged helper/dependency copies (verify original hashes before running), set WA_FC_ROOT to the extracted package, WA_FC_ORIGINAL to the folder containing saved pre-install original paths and WA_FC_DEPENDENCIES to the folder containing the exact original utils.js/dbConnection.js; never load a project environment file. Node built-in test runner and Python standard library only. The test scripts stub all DB and provider interfaces. For example on PowerShell:

    $env:WA_FC_ROOT = '<extracted package directory>'
    $env:WA_FC_ORIGINAL = '<separate exact baseline directory>'
    $env:WA_FC_DEPENDENCIES = '<separate unchanged dependency directory>'
    node --test "$env:WA_FC_ROOT/change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/sales.test.cjs" "$env:WA_FC_ROOT/change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/compare.test.cjs"
    python "$env:WA_FC_ROOT/change/WA_etfService_Final_FR01_FR02_Correction_2026-12-25/structure.py"

The fixture intentionally reproduces original failures as passing negative assertions; counts refer to test assertions/scenarios, not production events. File/source tests and model checks are sufficient to submit Step B, but actual concurrent database and local browser tests and independent closure are mandatory Step D/release conditions. Never treat synthetic pool results as engine proof. See current installer for focused FC-01–05 and rollback. No delivery artifact authorizes merge, migration, production release or entitlement activation.

## Delivery and rollback

Operational ZIP contains exactly routes/etf.js, httpdocs/etfCompare.html, install/INSTALL.md and this new change directory; no original copies or test dependencies, secrets, dumps, SQL or unrelated files. Verify manifest of final delivered files and package evidence manifest. Owner backs up originals manually and restores those exact files if required. Retain prior evidence and unchanged schema; code rollback does not undo committed records.

## Exact extracted deliverable evidence

The provisional ZIP was extracted to a separate scratch folder and all three final path hashes matched the staged candidate. Both fixtures were rerun from the extracted archive (16/16 and 25/25); static structure, exact three-file comparison and JS syntax succeeded. The included logs are from those extracted files. Final ZIP adds these evidence logs and manifests only; final member verification and exact byte comparison against tested operational files performed before delivery. Every final package member except the package manifest itself is covered by PACKAGE_SHA256SUMS.txt.
