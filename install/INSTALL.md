# INSTALL — WA Option D final documentation correction

Approved scope: main-only between projects; retained test service unused until assigned a new project branch. No source, environment, DB or Render settings change.

## Step C — installation

Local root: `C:\AppProjectwDB\WonderfulAppsProduction`. Expected branch `main`, clean, at `0dff1109bc4845bb3dc363dd666a7cc1728d224a` before installation. Confirm actual baseline; if different, stop and reconcile. Preserve owner _COPY rollback originals outside tracked paths. Verify original hashes below before copying.

Copy the five replacement files at exactly the paths below. Copy the entire NEW `change/WA_Option_D_2026-12-08/` directory into the project at that same path. **Do not copy this package-only `install/INSTALL.md` over the previous project installation record.** Keep it with the downloaded ZIP. This intentional exception preserves earlier installation evidence; all installed paths match ZIP paths. Synchronize the same installed files to the sole active Drive folder `My Drive/WonderfulAppProduction`.

| REPLACE path | Original SHA-256 | Final SHA-256 |
|---|---|---|
| `README.md` | `d69d0614c6c6153b5fbab26900c417c01abdbd00438d87e8df0508efb7f6c71e` | `8af88e22eaaa3ca00af0864dbf8e737e6a3b986b2bab245b3a7a836025c978d7` |
| `AGENTS.md` | `46b5b6f8fe0cf59a3ecf39683160eb183941f14d6ae6eedae1bcccb82ca04a6f` | `8dcbd423b0a28d440a01d24448fa449b70e02e0346103a860ff1fe2e08bbeb6b` |
| `.github/copilot-instructions.md` | `bd3c5114906025a841cafc4b33ed15091511f7a039203723f61eb45c56c14989` | `a15cc088c656a6a63872894e6036cfb49c7f63853f95b2a31df53753d47282e7` |
| `docs/WA_Refractor.md` | `3c5c21bf48c63e7e24895dc065e84d9c6eae8520ebde9fb66f71296d65f4cd4f` | `9baa8d9006cf8a69d5bbc0e27bdeba68d53ae6ee975bffa708774e1d3e68886a` |
| `docs/WA_Git_Repository_Restructuring_Completion_2026-12-08.md` | `09a04730501988e09787f0536d017a1f16842bd0d5fc0dc21c43de3a94564990` | `6e526cb67b914e0946a7b47e24e8e25f6c0be233aa4dd0dfb9f384358daa1ca7` |

## NEW evidence paths

- `change/WA_Option_D_2026-12-08/AGENTS.md.diff`
- `change/WA_Option_D_2026-12-08/AGENTS.md.verification.md`
- `change/WA_Option_D_2026-12-08/README.md.diff`
- `change/WA_Option_D_2026-12-08/README.md.verification.md`
- `change/WA_Option_D_2026-12-08/docs__WA_Git_Repository_Restructuring_Completion_2026-12-08.md.diff`
- `change/WA_Option_D_2026-12-08/docs__WA_Git_Repository_Restructuring_Completion_2026-12-08.md.verification.md`
- `change/WA_Option_D_2026-12-08/docs__WA_Refractor.md.diff`
- `change/WA_Option_D_2026-12-08/docs__WA_Refractor.md.verification.md`
- `change/WA_Option_D_2026-12-08/github__copilot-instructions.md.diff`
- `change/WA_Option_D_2026-12-08/github__copilot-instructions.md.verification.md`
- `change/WA_Option_D_2026-12-08/test_evidence.md`
- `change/WA_Option_D_2026-12-08/SHA256SUMS.txt`

## Step D — verify and accept

Verify all installed manifest entries using the previous PowerShell SHA-256 procedure with `$manifest = Join-Path $production 'change/WA_Option_D_2026-12-08/SHA256SUMS.txt'`. Expected 16 PASS (five documents, ten per-file evidence files, one test evidence file); the checksum manifest itself is excluded. Expected Git inventory: five modified documents and twelve new evidence files (17 total). Do not stage unrelated changes.

After successful local verification and separate owner authorization, commit and synchronize `main` through VS Code. Production On Commit remains unchanged and will automatically deploy; confirm Live at the new commit. No runtime regression suite is warranted. Do not create `reviseMore` until its project is approved; do not change the test service.

## Rollback

Before commit, restore the five owner-preserved originals (verify original hashes) and remove only the newly installed evidence directory after owner approval; synchronize restored files to Drive. After commit, use a separately authorized history-preserving revert and verify the deployment; no reset/force push. Preserve the earlier recovery and documentation evidence.
