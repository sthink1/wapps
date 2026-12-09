# Dependency remediation — test evidence

2026-12-09, reviseMore, localhost:8080, wapps_test_v2, Node 24.22.1, npm 11.19.1. Functional evidence is owner-executed and reported; assistant did not execute live tests. Prior accepted Stage 6 results preserved.

| Test | Stimulus / expected | Actual / disposition |
|---|---|---|
| DEP-01 | Load changed imports, bcrypt hash/compare, Sharp 1x1 image | Owner reports all PASS; npm audit 37 initially, 20 after ordinary fix, 1 after exact AWS upgrades, 0 after exact Sharp upgrade |
| DEP-02 | Home, login, existing weights, temporary weight create/edit/delete, logout | All expected, owner confirmed PASS |
| DEP-03 | Temporary person/image upload, display, refresh, delete image/person | PASS via FTPerson.html; FTPersonNew Step 2 fails authorization (RM-FT-01). Separate negative unauthorized access check not evidenced. Shared production R2 approved by owner; only temporary test assets used; cleanup owner confirmed. |
| DEP-04 | Tiingo, Polygon, Finnhub API tests; compare two symbols YTD/1Y/3Y/5Y | Owner confirmed expected display, PASS |
| DEP-05 | Controlled Contact Us email | Server sent log and owner confirmed receipt, PASS |
| DEP-06 | Malformed JSON POST /users/login | HTTP 400 generic error, sanitized log; PASS |
| DEP-07A | GET /tnna/version | HTTP 200, no-store, v1.2 code 3, PASS |
| DEP-07B | Password + email verification via TNNA | Email received, access/refresh credentials issued, PASS |
| DEP-07C | Bearer GET /tnna/me | Correct account, opt-in false, PASS |
| DEP-07D | Refresh | Both credentials issued, token rotated, PASS |
| DEP-07E | Replay old token, logout, retry revoked token | 401, Logged out, 401; PASS |

TNNA test created normal device, consent and authentication records in test DB, set test account update-email preference false. Logout revoked refresh credential; no claim of immediate access-token invalidation. No native Android or hosted Linux retest. Zero audit findings is not proof of absence of vulnerabilities. RM-FT-01 root cause and regression relationship unknown; do not change authorization to bypass. Review before release. No direct database cleanup authorized.

Remediation used npm install/audit fix with --ignore-scripts and explicit --save-exact AWS and Sharp upgrades; earlier force candidate was backed up then reverted. No --force in final remediation. Do not repeat installs or tests without identified need.
