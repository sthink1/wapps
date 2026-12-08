# Installation — WA Repository Documentation Reconciliation

**Date:** December 8, 2026  
**Scope:** Ten replacement Markdown documents and one new completion report. No application/configuration changes.  
**Approved baseline:** independent local `C:\AppProjectwDB\WonderfulAppsProduction`, final technical checkpoint `548951c3cfec412d7a5253589441c560c72d5f5e` (`main` and standby `development`).  
**Installation branch:** Owner must designate the documentation working branch before installing; this package does not authorize writing to, committing or pushing `main`, switching branches, or deploying. Prefer a separately authorized documentation project branch from approved `main` if the documents will be version-controlled. Drive snapshot must identify the selected branch and baseline.

## Manifest

| WA-relative destination | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `docs/WA_Refractor.md` | REPLACE | `9f281dfcbaaadbd181042c8eef482da645809d4fc047dfadac9fea060c233057` | `3c5c21bf48c63e7e24895dc065e84d9c6eae8520ebde9fb66f71296d65f4cd4f` |
| `standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` | REPLACE | `a1278f6bba09e19002e15f00e366125f966097d21af11c28fa22603de71bd769` | `0a8a901f82aa63c4df5af371e05111b31e1a8128351061749e97a021b9eab896` |
| `README.md` | REPLACE | `65263b073828afa8ff08158f3c234aa28f8d60de1b6e188e61db98a6c493e460` | `d69d0614c6c6153b5fbab26900c417c01abdbd00438d87e8df0508efb7f6c71e` |
| `CLAUDE.md` | REPLACE | `1592af227610ea87c6711cbbbbaa5e325487f2a04e84762f2d2258e45cb268e2` | `d9e52f734667d226b1c1c714cd81b7f020085862db40d6fe2c2b6d5dbbad418d` |
| `AGENTS.md` | REPLACE | `d3cab2f77a0989789e88538f1b0654aaab51eed2e03eac618ff912d814853652` | `46b5b6f8fe0cf59a3ecf39683160eb183941f14d6ae6eedae1bcccb82ca04a6f` |
| `TechSummary.md` | REPLACE | `3b15d2f2505362d58e4e14acb19ffc7a6f8e754d9882f284f3e16c38e036e206` | `c12fe28cb817dde41e09bdff07491c6d11584a4fbd0e4bed794d0dd6e42bb8ca` |
| `standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md` | REPLACE | `b28beb1d8a05af5ec14281518dfbbac56c56eb97eb4d03a310c10962109f4ae2` | `a1e3cfe56087906050cdf6f02d457e5fc94bd6e2f94b7ca4ef01e03c1524cd4f` |
| `standard/WA_File_Development_and_Delivery_Process.md` | REPLACE | `45c5d7d5386bb4ba96c6b51252c6b2a3bb6ecacfc21f57a1a576601ac4db7511` | `62471655506509a36e1e9fe6459380530f0ad835cc8fad817b8ef0a59c2a82bf` |
| `standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` | REPLACE | `e9dcfd16ac2a33b0b38f3239b359cc391de11026af8be5da17801968dd762cb6` | `7426c86deb92571ada7f056ac430d94a760e1b16cd9885d7262550bb2b71b9c2` |
| `.github/copilot-instructions.md` | REPLACE | `0b47fdeb0b09881455fb8fe3edb61e99aaa474bbc243c19810f95257ec9cd5cc` | `bd3c5114906025a841cafc4b33ed15091511f7a039203723f61eb45c56c14989` |
| `docs/WA_Git_Repository_Restructuring_Completion_2026-12-08.md` | NEW | `—` | `09a04730501988e09787f0536d017a1f16842bd0d5fc0dc21c43de3a94564990` |

All original hashes refer to the exact authoritative Google Drive originals. No original files are included in the ZIP.

## Owner installation — Step C

1. Extract ZIP outside the active WA project. Confirm approved branch, clean working state and the correct local destination. Verify every extracted operational file against final SHA-256 in the manifest, and every destination marked REPLACE against the original SHA-256. Local Git line-ending differences may cause a mismatch even if text is equivalent; stop and reconcile the exact local baseline rather than overwrite blindly. Confirm the NEW path does not already exist.
2. Preserve owner-controlled `_COPY` originals outside any proposed commit, with the exact WA-relative paths recorded. Do not overwrite older backups. Copy only the ten replacements and new report to the listed project paths. `install/` and `change/` are package evidence, not application files; retain the complete ZIP separately, or place evidence in the designated project folders only as explicitly approved, without overwriting unrelated existing evidence.
3. Verify installed SHA-256 against manifest. Manually synchronize the eleven installed documentation files to the sole active authoritative `My Drive/WonderfulAppProduction` folder; record branch, commit and any approved uncommitted changes. Do not delete the retired Drive folder or overwrite the historical archive.
4. Report installation completion. Do not commit/push/merge/deploy as part of installation.

Example local hash check (PowerShell, read-only):

```powershell
$root = 'C:\AppProjectwDB\WonderfulAppsProduction'
Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root 'README.md')
git -C $root status --short --branch
```

Compare every path to its manifest row; expected changes are limited to approved documentation paths (and any explicitly approved evidence).

## Step D acceptance

Confirm all eleven installed checksums, the correct branch and intended changes, and consistency of active authority, standby/test/project branch lifecycle and preserved historical records. Confirm no source/configuration changes. No runtime regression tests required for this Markdown-only package. Only after acceptance and separate owner authorization may the owner commit/synchronize; a push to a Render-monitored branch may deploy automatically. Production merge/deployment remains separate.

## Rollback

Before any authorized commit, restore each owner-maintained original `_COPY` byte-for-byte to its exact destination; remove only the newly added report if its hash matches this package and no later work depends on it. Verify restored original hashes, working state, and manually synchronize the restored documentation to Drive. Do not reset/clean the repository or alter runtime settings. If already committed or deployed, stop for an agreed non-destructive rollback.

## Evidence

`change/` contains complete diffs, separate per-file verification reports, test evidence and SHA-256 checksums. No `.original` files, secrets, database or source files included. Package verification was done in a separate working container; local installation, Drive synchronization and acceptance remain owner actions.
