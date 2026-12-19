# RM-BU-01 — Budget record confirmations
December 19, 2026 | reviseMore | Step B

## Manifest — seven complete replacements
| WA-relative path | Action |
|---|---|
| httpdocs/BinForm.html | REPLACE |
| httpdocs/BoutForm.html | REPLACE |
| httpdocs/BsubscriptionForm.html | REPLACE |
| httpdocs/BloanForm.html | REPLACE |
| httpdocs/BleaseRentForm.html | REPLACE |
| httpdocs/BestimateAllowanceForm.html | REPLACE |
| httpdocs/BcardForm.html | REPLACE |

Only the seven httpdocs/ files are operational. change/ and install/ are package evidence and instructions, not public web assets. No changes to budget.html, routes/budget.js or other files.

## Original and replacement SHA-256
| File | Original | Replacement |
|---|---|---|
| BinForm.html | `bc343a01941a2275e32c5c9f6e69ccc9a02f51370d2fa71bf0884241d48f6f10` | `bf0c390a4283a35996b631e90e3fca8219c3c720723431f854e72b953534f2ad` |
| BoutForm.html | `7bf40351bf13ca73f1d819c72dd3441b1d76bf74e63f56220eede72287b3b043` | `b5a9b48b6d002238e94df76c2982971bed0d900fe580e62ced0b023ac00bbc19` |
| BsubscriptionForm.html | `f96ad42c8f1e8c91843ec9bdbb00eb088ba7d85e55deaf917e19e4f11618e6df` | `61fd78da1d1d9569e7c0e2888b83a2cca081b1fda2962a36334a6474c3a266cc` |
| BloanForm.html | `af53dce2cb90f8b6697c3597b8f3d3129d205ee2db1125fb78ebb4a3e7a8eeda` | `4a2a209d0f2ae601f376f4445f6536eee065222765959b185b753f58fe536833` |
| BleaseRentForm.html | `8b9a72fc46ea4b172a3477a8a21427a936b84951b9e5b65fb738a21410ccc185` | `5cce86f4a6a68474ef4990af994d7599e070b9a1c23cab3f0a4280f253489d1c` |
| BestimateAllowanceForm.html | `b7ee5f06001af3f2c3527d5a08c84a6f41bffe38a97ed7466b2ab8183359821e` | `81bf3b1b536a884fe5a6ab8b2fe5980c3bc379e46ca1b241f6a55f28bb064cda` |
| BcardForm.html | `942179c275cbac3f88485c786ee2da63f7a8542453a39385f2a0e0f4666313db` | `ebfc77e43e890584ddfaf55da2f3bd66f788ce8f7743c6d2e5d18710dac32a78` |

## Step C — local manual installation and synchronization
1. Extract this ZIP to a separate temporary directory. Review the complete diffs, separated behavior/format diffs, per-file reports and test evidence.
2. In C:\AppProjectwDB\WonderfulAppsRender verify reviseMore and confirmed checkpoint a5a6ca0 (or understood later work). Inspect git status; do not discard unrelated changes. Verify original checksums with:
   ```powershell
   Get-FileHash .\httpdocs\BinForm.html, .\httpdocs\BoutForm.html, .\httpdocs\BsubscriptionForm.html, .\httpdocs\BloanForm.html, .\httpdocs\BleaseRentForm.html, .\httpdocs\BestimateAllowanceForm.html, .\httpdocs\BcardForm.html -Algorithm SHA256
   ```
   Stop if any source differs. Back up all seven originals outside httpdocs using the established owner backup procedure; verify backup hashes.
3. Copy only the seven complete replacement files into their exact httpdocs/ relative destinations. Re-run the hash command and compare with replacement hashes. Do not install in production.
4. Owner manually synchronizes only the approved replacements to authoritative WonderfulAppsRender Google Drive. Confirm installation and synchronization before Step D. No commit, merge or deployment authorized merely by delivery.

## Step D — controlled local acceptance (proposed, not executed)
Use authorized local development test account/database and safe synthetic entries. Confirm current source is served on reload; DevTools Console/Network open to catch errors. Use one session, navigate to each of seven forms.
- Verify layout unchanged: entry form, message area (after Save/New/Delete), Existing Items table and all controls unchanged in location; no unintended blank area.
- For each form create a distinctly labeled test item; verify type-specific “record created” message stays visible after reset, page scrolls to existing message area, refreshed Existing Items table shows saved item, and one successful POST only. Check desktop and a narrow viewport where practical; do not repeat deferred physical iPhone testing.
- Select same test row; verify preexisting editing behavior and populated values; update its note or another safe test field. Verify typed “record updated”, scroll, correctly updated row and one PUT. Delete only that test row after confirming; verify typed “record deleted”, scroll, row removed, one DELETE. If you plan to retain temporary test records, record IDs for later authorized cleanup rather than deleting them.
- If practical, exercise one invalid save with no mutation and confirm applicable validation remains visible; Step B already simulated errors for all forms. No need to induce actual network/service failures or repeat accepted authentication and recurrence tests. Do not touch actual user records, main, staging or production.
- Report observed outcomes and any console/network errors. Owner commits/synchronizes only after acceptance. Merges and deployment separately authorized.

## Rollback
Restore the seven verified originals from owner backups at identical relative paths; verify original SHA-256 and manually synchronize. Do not discard unrelated changes. This rolls back source only; test records created during acceptance are not removed by source rollback, so track test record IDs and clean up only under authorized test-data procedure.
