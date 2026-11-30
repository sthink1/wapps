# Per-file verification — services/stage6Environment.js
November 30, 2026 | P01 Step B | REPLACE

Authority: Google Drive My Drive/wonderfulApp/services/stage6Environment.js (file ID 1pXyJtQGWLiz9il_cRbNQVoTpOqMHwmxG); root README and approved WA_File_Development_and_Delivery_Process.md v1.1. Approved scope: existing staging service may use wapps_test, wapps_production_v2, wapps_test_v2; no new environment variables or access control features. Preserve existing security constraints and accepted test evidence.

Original SHA-256: `c85e89823706441bc0bb399ec73b9f04d5e44c3db3cd71915d547fc6a8e98f9f`

Final SHA-256: `ce2d426e42dc026e5f0fe386084c4c9279c7242c5f0841bb5f9e25d4eac5653a`

## Complete original-to-final comparison
See stage6Environment.js.diff. All changes are limited to three hunks: explicit hosted staging database set and staging-only recognition; extend matching database/user identity check to approved databases; add wapps_test_v2 to both existing production exclusion lists; extend existing staging pool requirement to all three recognized Helio databases. The latter exclusion is a consequential implementation decision to maintain the existing test/production separation rule. No unrelated formatting changes; original LF line endings retained. No change to local permissions, legacy test database support, production release gate, origin restrictions, cookie flag, connected database/UTC checks, TLS requirement or production pool checks. No additional environment variables. No change to dbConnection.js or server.js. All other source unchanged.

## Verification
Node v22.16.0, isolated working copy. Syntax check passed. Existing group0d test suite (16 tests) and new migration suite (40 tests) passed (56/56 total); existing R20 suite 27/27 assertions passed. Exact final source used for all runs. New tests cover each staging DB and incorrect identity, TLS, pool, origin, node mode, connected DB/UTC, local exclusions and production gate/test_v2 exclusions. Existing tests are unmodified and not included in ZIP. See test-evidence.txt. No live services or real data used. Production Node 24.22.1 and actual Plesk privileges, TLS, connectivity, access restrictions and deployment have not been tested. No claim of hosted acceptance. New test database user is assumed to match database name, consistent with approved setup; stop if different.

## Risk and rollback
This intentionally allows staging to connect to genuine production_v2 during controlled migration. Owner states exclusive test-service access; technical access restriction is not independently verified; no new access restriction is introduced. Never run both services against production_v2 after release: restore test isolation using test_v2 and its separate user before reopening production. Do not deploy this file to main without separate authorization. Rollback: restore exact owner-maintained original from outside repository, verify original hash above, and restore prior staging DB settings if changed, with owner authorization. Do not delete any database.
