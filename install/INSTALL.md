# RM-WT-02 — Consolidated Weights Delete modal correction
December 17, 2026 | reviseMore | Step B delivery

## Manifest
| WA-relative path | Action |
|---|---|
| httpdocs/Weights.html | REPLACE (complete source; retains accepted newest-first revision RM-WT-01) |

Authoritative file: WonderfulAppsRender Google Drive, httpdocs/Weights.html, ID 1ePlGJnXIRQ5TXQy8uDbroOQrTXMVgU3Z; modified 2026-12-17T19:38:12.304Z.
Original SHA-256: f3a5a1dd3596fbc550134a9d62035154edf9b5ddd8f2075f2c56aca871a69481
Replacement SHA-256: 9410c1a5a7f954f42cec2f4b871542319a2454ff9f94064d00f66169d097d2c0

Only operational source is httpdocs/Weights.html. install/ and change/ are delivery material; retain them separately and do not publish them under httpdocs. No new operational files.

## Step C — owner review and manual installation
1. Unzip into a temporary directory and inspect change/Weights.html.diff, change/Weights.html.verification.md and change/test_evidence.md.
2. In C:\AppProjectwDB\WonderfulAppsRender verify the branch is reviseMore; inspect git status and preserve all existing changes. Owner-reported synchronized checkpoint 11c7d30 is historical; the current authoritative Drive file is the accepted RM-WT-01 candidate. No claim of independent local Git status/commit verification.
3. Verify the local existing file, using PowerShell in the project:
   ```powershell
   Get-FileHash .\httpdocs\Weights.html -Algorithm SHA256
   ```
   Stop and reconcile if the hash is not the original SHA-256 above. Retain an owner-controlled pre-change copy outside httpdocs, verify its hash and keep it for rollback.
4. Copy only the complete replacement at the ZIP-relative httpdocs/Weights.html to the same project-relative destination. Recheck the file hash equals the replacement hash above.
5. Manually synchronize this exact replacement to the active WonderfulAppsRender Google Drive copy. Confirm both match the replacement hash. Do not install in the production worktree.
6. No GitHub commit/push, merge, deployment or database mutation authorized by this source delivery.

## Step D — local acceptance (separate)
Use the established local development environment, permitted test account and nonproduction test database. No repeat of accepted unrelated tests.
- Reload Weights online (if stale, verify actual served file/version before taking cache action). Open Developer Tools Console, clear previous errors; click DELETE. Both fields must be blank; no toISOString error; Cancel closes; reopen after setting fields and canceling: both blank and old error cleared.
- With existing returned weight rows, compare the displayed earliest/latest label. Test missing dates (native browser required-field validation may appear before JS), reversed range, and a range wholly below or above the actual earliest/latest returned record dates. Expect rejection, no DELETE request in Network, no record changed. Screen size/scroll position does not restrict the valid range.
- To safely test actual deletion, use only a specifically authorized disposable test record/date in the isolated test database. Confirm the chosen range contains no other records before submission. If no safe disposable fixture exists, stop after nonmutating checks and arrange an isolated fixture rather than delete existing records. With authorized fixture: valid inclusive range submits once; success closes modal, refreshes table/chart/label, and leaves newest-first ordering, remaining rows, Incr/Decr and activity groups intact. Check only affected rows; do not do a bulk deletion. Do not test null bounds by deleting real data.
- Report results and screenshots or console/network observations. Source acceptance/commit and synchronization authorization are separate; production merge/deployment require separate approval.

## Rollback
Restore the byte-verified RM-WT-01 original file from your backup to httpdocs/Weights.html, manually synchronize that exact file to authoritative Drive, confirm the original checksum and reload online. This preserves the previously accepted newest-first order. This is source rollback only; it cannot restore records deleted during an actual test. No DB changes were performed during Step B.
