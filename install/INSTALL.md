# WA RM-UI-01 — Login KMLI appearance and Ancestor MENU
December 19, 2026 | reviseMore | Step B

## Installation manifest
| WA-relative destination | Action |
|---|---|
| httpdocs/login.html | REPLACE (complete file) |
| httpdocs/FTAncestor.html | REPLACE (complete file) |

| File | Original SHA-256 | Replacement SHA-256 |
|---|---|---|
| login.html | 3620f0197fb4346239ea531e8065a174586933dd5293bb1657b29565b676b524 | 1c1142ede83f97f5800a7d85f3133ec15f8f296de4a4e26309161bc0c0f2ac7a |
| FTAncestor.html | f808fda97ad993a0f6584ef772b31ead9bc091c27f088cf1ecbed6a13a66c19d | 6e5a9e4e6b573ab94cf6ecbc67473ba7362b6a569c87c0f9373c57693690d7b7 |

Only listed operational files belong in httpdocs. install/ and change/ are delivery evidence, not public web assets. track.html, routes/track.js, dependencies and all other operational files excluded.

## Step C — owner review, install, synchronize
1. Extract ZIP into a separate temporary directory; review both .diff and .verification.md files and change/test_evidence.md. change/SHA256SUMS.txt covers all package members except itself.
2. Confirm local branch reviseMore at synchronized checkpoint 48a8c8a (or understood later work); inspect git status without discarding unrelated changes. From C:\AppProjectwDB\WonderfulAppsRender check existing files:
   ```powershell
   Get-FileHash .\httpdocs\login.html, .\httpdocs\FTAncestor.html -Algorithm SHA256
   ```
   Stop on any mismatch; back up originals outside httpdocs and verify their original hashes. Preserve owner backups for rollback.
3. Manually copy the two extracted files into the same relative httpdocs destinations. Verify replacement hashes with same command.
4. Owner manually synchronizes replacements to authoritative WonderfulAppsRender Google Drive. Confirm local and Drive bytes. Do not install in production.
5. Notify when installation/synchronization complete. Commit/sync only after Step D acceptance; merges/deployments separately authorized.

## Step D — targeted local acceptance (after installation)
Use the local development server, an authorized test account and a permitted existing Family Tree record; no database writes or changes to production. Ensure current source is served (local browser reload; inspect installed file hash if stale). Open Console/Network and clear old entries; preserve log as useful.
- Open login.html while signed out. Confirm bright yellow behind the checkbox/label only, bold black KMLI text, ordinary form appearance unchanged, no visual overlap or clipping. Check native default unchecked and click label on/off. Check narrow viewport if convenient, not a repeat of deferred physical iPhone testing. Confirm the checkbox remains usable by keyboard (Tab and Space). Leave unchecked for ordinary test login, or choose the desired KMLI state based on test-account needs. Complete ordinary authorized login/verification only as necessary to reach Family Tree; no new account or security change required. Both values already verified in isolated Step B source execution; do not repeat full persistent-session testing without a regression reason.
- In one signed-in session open an existing person's Ancestor Tree. Confirm BACK and MENU labels, normal visible tree, and click MENU to reach FamilyTree2.html. If needed, navigate back into the ancestor tree to confirm BACK works from existing navigation history. No Person creation, modification or deletion.
- Report actual appearance, navigation and unexpected Console errors. After acceptance, owner commits/synchronizes. No production/main merge or deployment authorized.

## Rollback
Manually restore exact original backups to both httpdocs destinations (or just the affected file if instructed), verify original hashes and synchronize restored bytes to authoritative Drive. Reload local page. Do not discard unrelated working changes. No database rollback required.
