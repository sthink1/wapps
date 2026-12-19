# WA RM-HM-01 — Home authentication controls and initialization
December 19, 2026 | reviseMore | Step B

## Manifest
| WA-relative path | Action |
|---|---|
| httpdocs/home.html | REPLACE (complete file) |

Authoritative WonderfulAppsRender Google Drive file ID 1dFZhuSrQMrJnS9LZBRXsSqkbpb9-dxt6, last modified 2026-12-08T22:52:21.200Z.
Original SHA-256: ea62c6a72933ee185f0df630e861b4b575f82ae9aa551989d83f9a67eebce81f
Replacement SHA-256: 436ab3caa3dc1bb8f9bfdf427bd5729c312e0236e1fec1a5230d98ad61c11bd5

Only the listed source file is operational. install/ and change/ contain installation and verification evidence, not public web assets. No other source file or database change.

## Step C — manual review and installation
1. Extract ZIP to a separate temporary directory. Review change/home.html.diff, change/home.html.verification.md and change/test_evidence.md.
2. In C:\AppProjectwDB\WonderfulAppsRender, confirm branch reviseMore and inspect git status without discarding changes. Prior independently verified synchronized checkpoint 3213d6e. Verify the local original hash:
   ```powershell
   Get-FileHash .\httpdocs\home.html -Algorithm SHA256
   ```
   Stop if it differs from above. Back up the original outside httpdocs, verify its original hash and preserve it for rollback.
3. Copy only the extracted complete httpdocs/home.html over its same relative destination. Confirm the replacement hash.
4. Owner manually synchronizes the replacement to the authoritative WonderfulAppsRender Drive copy. Confirm local and Drive bytes. Do not install in production.
5. No commit/push, merge, deployment or database mutation is authorized by delivery alone.

## Step D — controlled local acceptance; combine related tests
Use the local development server and authorized test database/account, preferably the same browser/network for comparison. Open Developer Tools Console and Network, clear previous entries and optionally preserve log across navigation.
- Signed-out Home: Login and Create Account visible; Logout and Change Password absent; Not Logged In. Click a restricted app, Subscription, Notifications: Login Required; popup button says Create Account; body wording for application popup uses Create Account. Confirm Close and the two links go to login.html/register.html without actually creating an account unless authorized separately.
- Log in with a test account; Login/Create Account absent, Change Password/Logout displayed, username correct, KMLI label only if verified remembered session. Entitled buttons usable after successful subscription check, unavailable ones retain disabled state and title. Non-admin/admin behavior unchanged; for admin only the verified server response grants admin control. Check existing info/modal behavior if relevant.
- Navigate from an entitled page (e.g., Weights) back Home. Verify earlier identity and eventual application buttons. In Network look for one GET /users/session-status for ordinary valid-token restore (rather than two issued by original Home), one /subscriptions/status, one /users/is-admin. Refresh path can correctly require a separate follow-up status request. Timing depends on server/network and PWA; note actual observed duration and whether improvement is acceptable. The user declined a new pending message; transient disabled application state can still occur during mandatory verification.
- Logout: confirm correct alert and signed-out buttons after return. If requested/needed, exercise expired remembered or ordinary session and offline recovery in isolated test setup; ensure no stale authorization. No staging/production tests, no wholesale rerun of accepted previous tests.
- Report observations including unexpected console errors and request counts. Commit/synchronize only after owner acceptance; merges/deployments separately authorized.

## Rollback
Manually restore original backup to httpdocs/home.html, synchronize exact original bytes to authoritative Drive, verify original checksum and reload online. Do not discard unrelated project changes. No DB rollback needed.
