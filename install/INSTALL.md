# Installation — single active development authority (December 9, 2026)

**Supersedes the earlier WA_Two_Worktree_Documentation_2026-12-09.zip. Do not install that package.**

Target only `C:/AppProjectwDB/WonderfulAppsRender` on `reviseMore` (starting checkpoint `ebe68e7`); matching Google Drive: `My Drive/WonderfulAppsRender`. Do not install in WonderfulAppsProduction or the archive. Review and approve all proposed documents, including the six supporting authority corrections, before installation. No dependency upgrades are included.

1. Extract ZIP outside the project. Confirm `git status --short --branch` and the expected branch. Verify original hashes below against local files; stop if any mismatch or NEW destination already exists. Preserve owner `_COPY` backups outside tracked paths.
2. Copy only the nine operational files below into WonderfulAppsRender at their listed paths; retain change/install evidence separately or under the established folders intentionally. Do not copy package.json, package-lock.json, secrets or other project files.
3. Verify installed final hashes with `Get-FileHash -Algorithm SHA256` and compare to manifest. Review `git status --short --branch` and the documentation diffs. No application regression test is required for this documentation-only package.
4. Owner synchronizes only the development Drive snapshot, excluding secrets, signing assets, .git, generated dependencies and sensitive logs/dumps. Record branch and uncommitted candidate status. Do not update production Drive or archive.
5. After acceptance and explicit authorization, stage only the nine listed documentation paths (not `git add .` or Commit All). Inspect `git diff --cached --name-only` and `git diff --cached --stat` before committing. Existing unapproved package.json and package-lock.json changes must remain unstaged. Push separately only when authorized; Render auto-deploy may follow a push.
6. At eventual approved integration, Git merges the tracked documentation into main; reconcile any necessary non-tracked evidence separately. Verify and synchronize main before the authority transition. No merge/deployment is authorized by this package.

## Destination manifest

| WA-relative path | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `README.md` | REPLACE | `8af88e22eaaa3ca00af0864dbf8e737e6a3b986b2bab245b3a7a836025c978d7` | `f34b30eca68f61aea39c0902cca74e455f6232eff991fa49d0b7c0be1541b90a` |
| `AGENTS.md` | REPLACE | `8dcbd423b0a28d440a01d24448fa449b70e02e0346103a860ff1fe2e08bbeb6b` | `44d0d45cea16bf0cb42bf9b8eb1fade9460b6a16cf3684c8194276cc4bcecf7b` |
| `CLAUDE.md` | REPLACE | `d9e52f734667d226b1c1c714cd81b7f020085862db40d6fe2c2b6d5dbbad418d` | `7cc26448ee9d68b4278d79a002392caf633ea43feb5b2026fcbdb8f860ef17b5` |
| `TechSummary.md` | REPLACE | `c12fe28cb817dde41e09bdff07491c6d11584a4fbd0e4bed794d0dd6e42bb8ca` | `d98c5ad74b0a6f134fd93ad75e65a98d8288b0c130afcd66c2b15dad8d2a58c7` |
| `standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` | REPLACE | `7426c86deb92571ada7f056ac430d94a760e1b16cd9885d7262550bb2b71b9c2` | `423452e9c6d800932e35885b393bf51f650fa06d91f78ab7a8de81d9c0375304` |
| `standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md` | REPLACE | `a1e3cfe56087906050cdf6f02d457e5fc94bd6e2f94b7ca4ef01e03c1524cd4f` | `d71bffd0f0eec6a41a74ffe1ccfc2a4ebd9a1aec5a76697999ea7087bc132371` |
| `standard/WA_File_Development_and_Delivery_Process.md` | REPLACE | `62471655506509a36e1e9fe6459380530f0ad835cc8fad817b8ef0a59c2a82bf` | `2401223bc5290737e156a6e1348ac214f15b61e22ba6d2b0917829ae007f5cd7` |
| `standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` | REPLACE | `0a8a901f82aa63c4df5af371e05111b31e1a8128351061749e97a021b9eab896` | `55b38390c2f4bcf4ac0b39ce5d47f9721461f0b85b33da56b381627a72870f8f` |
| `docs/WA_Two_Worktree_Operating_Procedure.md` | NEW | `—` | `2b040f416a8764ad35b73a41988218df3caa6b5291ac65922f4ff46a2cc54236` |

## Selective staging reference (only after acceptance and authorization)

```powershell
git add -- "README.md"
git add -- "AGENTS.md"
git add -- "CLAUDE.md"
git add -- "TechSummary.md"
git add -- "standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md"
git add -- "standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md"
git add -- "standard/WA_File_Development_and_Delivery_Process.md"
git add -- "standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md"
git add -- "docs/WA_Two_Worktree_Operating_Procedure.md"
git diff --cached --name-only
git diff --cached --stat
```

If any unrelated path is staged, stop and reconcile before committing.

## Rollback

Before commit, restore the eight exact owner backups and remove only the new procedure if installed by this package; preserve the existing package-file candidates. Verify hashes and synchronize the active development Drive only as authorized. After commit, use a separately approved targeted Git rollback; never reset or clean unrelated work. No production, database or hosted rollback is implied.
