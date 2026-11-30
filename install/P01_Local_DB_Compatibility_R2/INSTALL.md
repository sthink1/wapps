# WA P01 R2 — local database compatibility
2026-11-30 | Step B deliverable | manual owner installation only

## Manifest and exact destinations
| WA-relative path | Action | SHA-256 |
|---|---|---|
| services/stage6Environment.js | REPLACE | `43dd852ce89a4c4f526ff539cd64432688710b40129607a1abc2816569d1c711` |
| tests/p01.migration-environment.offline.test.js | REPLACE | `866f51f27d8f3acb71c4d0789a9bc7558c91d0bdf57aef736bc4e3280ca224db` |
| change/P01_Local_DB_Compatibility_R2/ | NEW evidence directory (all files) | See SHA256SUMS.txt |
| install/P01_Local_DB_Compatibility_R2/INSTALL.md | NEW instructions | See SHA256SUMS.txt |

The revision-specific evidence directory preserves prior accepted R1 evidence. Extract outside WA. Review complete per-file diffs and reports. Verify local R1 original hashes before copying either replacement:
- services/stage6Environment.js: `ce2d426e42dc026e5f0fe386084c4c9279c7242c5f0841bb5f9e25d4eac5653a`
- tests/p01.migration-environment.offline.test.js: `a140f013142271e589b743a0d97c51a9ec337650caf3ec35988ca72895406143`

Preserve both R1 files as owner-managed backups (do not overwrite the original pre-R1 backups). Stop if either hash differs or a NEW destination exists. Verify archive files against change/P01_Local_DB_Compatibility_R2/SHA256SUMS.txt (paths relative to ZIP/project root, manifest excludes itself). Manually install exact WA-relative paths, reverify hashes, synchronize to authoritative Drive. Do not commit, merge, deploy, suspend or import data yet.

## Step D acceptance
From C:\AppProjectwDB\WonderfulAppsRender on reviseLogIn, confirm baseline 416b599 and Node v24.22.1. Run:

```powershell
Get-FileHash services/stage6Environment.js,tests/p01.migration-environment.offline.test.js -Algorithm SHA256
node --check services/stage6Environment.js
node --check tests/p01.migration-environment.offline.test.js
node --test tests/group0d.environment.test.js tests/p01.migration-environment.offline.test.js
node tests/r20.environment-compatibility.offline.test.js
```

Expected: 85/85 node tests (16 Group 0d + 69 P01), plus 27 R20 assertions. No server, real database, or network required. Stop on errors and return outputs. Existing group0d/R20 test files are unchanged and not included.

## Configuration reference (later separately authorized)
Local: WA_ENV=local, NODE_ENV=development, DB_HOST=morty2.heliohost.org, DB_PORT=3306, DB_SSL=required, DB_NAME and DB_USER both equal the chosen approved database (wapps_test, wapps_production_v2, wapps_test_v2). Use existing private password. APP_PUBLIC_ORIGIN and WA_ALLOWED_ORIGINS=http://localhost:8080; PUBLIC_BASE_URL=http://localhost:8080 recommended. Local pool policy unchanged; use 5 for Morty2. Staging still requires NODE_ENV=production, exact staging HTTPS origin/base URL/allowed origin and pool=5. Production gate and test DB blocklist unchanged. No additional variables. Do not connect local/staging to production_v2 after release; duplicate into test_v2 and switch before reopening. This is an operational restriction, not automatically enforced. No hosted testing, privileges, or TLS negotiation certified here.

## Rollback
Restore both exact R1 backups, verify original hashes above, preserve R2 evidence separately and run the original 56 node tests and 27 R20 assertions. Do not delete prior R1 evidence or overwrite original pre-R1 backups. No Render or database rollback necessary for local installation alone.
