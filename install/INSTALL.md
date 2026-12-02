# WA P01 — staging database compatibility | Step B
November 30, 2026

## Scope and prerequisites
Install only in the owner-approved WA development workspace/branch, not main or production. Review diff and verification report first. Source baseline is authoritative Google Drive. Confirm local baseline hash matches. No hosted configuration changes or DB operations are authorized by this package. Production remains unchanged. New production_v2 database owner-confirmed created; schema/data/privileges/connectivity not verified by this package.

## Manifest
| WA-relative path | Action | SHA-256 |
|---|---|---|
| services/stage6Environment.js | REPLACE | `ce2d426e42dc026e5f0fe386084c4c9279c7242c5f0841bb5f9e25d4eac5653a` |
| tests/p01.migration-environment.offline.test.js | NEW | `a140f013142271e589b743a0d97c51a9ec337650caf3ec35988ca72895406143` |
| change/stage6Environment.js.diff | NEW evidence | See SHA256SUMS.txt |
| change/stage6Environment.js.verification.md | NEW evidence | See SHA256SUMS.txt |
| change/test-evidence.txt | NEW evidence | See SHA256SUMS.txt |
| change/SHA256SUMS.txt | NEW evidence | Manifest excludes itself |
| install/INSTALL.md | NEW instructions | See SHA256SUMS.txt |

If any NEW path exists, stop and reconcile rather than overwrite. Extract ZIP to a separate temporary location. From project root, PowerShell `Get-FileHash services/stage6Environment.js -Algorithm SHA256` must return `c85e89823706441bc0bb399ec73b9f04d5e44c3db3cd71915d547fc6a8e98f9f` before replacement. Retain original as owner-managed `_COPY` outside tracked source. Copy operational files manually to exact paths, and preserve evidence/instructions in indicated folders. Verify all package hashes before and after copying (SHA256SUMS.txt). No secrets included.

## Step D local acceptance (after owner installation)
From approved workspace, verify `node -v` is v24.22.1, then run:

```powershell
node --check services/stage6Environment.js
node --test tests/group0d.environment.test.js tests/p01.migration-environment.offline.test.js
node tests/r20.environment-compatibility.offline.test.js
```

Expected: 56/56 tests, 27 R20 assertions, no failures. Do not run synthetic DB migration scripts against production_v2. No live DB or HTTP requests are needed for these tests. Report output. Stop on mismatch. Owner synchronizes accepted files to Drive under established process; commit, merge, deployment, DB provisioning/import and Render changes are separate gates.

## Configuration reference (later authorized hosted test only)
WA_ENV=staging, NODE_ENV=production, DB_HOST=morty2.heliohost.org, DB_PORT=3306, DB_SSL=required, DB_CONNECTION_LIMIT=5. DB_NAME and DB_USER must both equal wapps_test, wapps_production_v2 or wapps_test_v2 as appropriate. APP_PUBLIC_ORIGIN, PUBLIC_BASE_URL and WA_ALLOWED_ORIGINS all remain https://wapps-stage6-test.onrender.com. Keep existing production release gate unset in staging. No new variable. Private DB_PASSWORD must match selected database user. Do not connect staging to production_v2 until separately authorized after source freeze and migration validation; owner exclusive-access assumption is not verified. Before public release, duplicate accepted DB into wapps_test_v2, use its dedicated user, verify isolation and disconnect staging from production_v2. Original production DB preserved. No actual Render or HelioHost configuration changed by this package.

## Rollback
Restore owner `_COPY` of services/stage6Environment.js; verify original SHA-256 `c85e89823706441bc0bb399ec73b9f04d5e44c3db3cd71915d547fc6a8e98f9f`. Remove only newly installed test file if necessary after preserving evidence. If later hosted settings changed, restore previous known-good staging pairing with separate approval. Do not modify main, deploy, delete databases or change production during local rollback.
