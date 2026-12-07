# Installation — documentation archive reconciliation

December 7, 2026. Scope: Group A only. Target: C:\AppProjectwDB\WonderfulAppsProduction (main worktree), then owner synchronizes active Google Drive WonderfulAppProduction. Do not install to the archive or development worktree.

Back up each original outside the active tree or as owner-maintained _COPY; check its SHA-256 if baseline has changed. Copy only the listed complete replacements and the uniquely named evidence/instruction subfolders. No existing evidence files overwritten.

| WA-relative path | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `README.md` | REPLACE | `a31aad392a060664ce068056ca0dd335c3fa9a2776309fbf5ffab548f3b9551b` | `65263b073828afa8ff08158f3c234aa28f8d60de1b6e188e61db98a6c493e460` |
| `CLAUDE.md` | REPLACE | `527943e3829baac952dade663530bd0f915f5bfeed5dd11386fa8fd50ffd2ea8` | `1592af227610ea87c6711cbbbbaa5e325487f2a04e84762f2d2258e45cb268e2` |
| `TechSummary.md` | REPLACE | `55b24821246f2099706d5a963cd9d052fa59941208e5b4d0e5292f3ea4455362` | `3b15d2f2505362d58e4e14acb19ffc7a6f8e754d9882f284f3e16c38e036e206` |
| `AGENTS.md` | REPLACE | `489c93f20171739e4fd5ad675a1cbacf90c6f9f4e3ae5925bc6a9115d1b03197` | `d3cab2f77a0989789e88538f1b0654aaab51eed2e03eac618ff912d814853652` |
| `.github/copilot-instructions.md` | REPLACE | `934ad212bda749049c388c2f998853618214c907da46ae59a6d011464b93e7eb` | `0b47fdeb0b09881455fb8fe3edb61e99aaa474bbc243c19810f95257ec9cd5cc` |
| `standard/WA_File_Development_and_Delivery_Process.md` | REPLACE | `71117e94776d9b1a9080e2ebf2d811babc1c24a20c8fffbed057d74e8c1894f9` | `45c5d7d5386bb4ba96c6b51252c6b2a3bb6ecacfc21f57a1a576601ac4db7511` |
| `standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` | REPLACE | `fbed3cf0af0262c9940b80b4d834916378a1fb64a541137910b9f6d58432f74f` | `e9dcfd16ac2a33b0b38f3239b359cc391de11026af8be5da17801968dd762cb6` |
| `standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` | REPLACE | `7bf639dea24e59d341f9e1721c9f8eac0198d644b039924d0e579a2932268e1e` | `a1278f6bba09e19002e15f00e366125f966097d21af11c28fa22603de71bd769` |
| `standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md` | REPLACE | `eb109823aa41645962b66ff08bea61b8ba6f38de41721653a8ce7d8bc3d4d8f9` | `b28beb1d8a05af5ec14281518dfbbac56c56eb97eb4d03a310c10962109f4ae2` |

Use PowerShell `Get-FileHash -Algorithm SHA256 -LiteralPath <file>` to compare if needed. No runtime testing required; verify document replacements and preserve the archive. Rollback by restoring the pre-install originals; remove only this package’s new evidence/instruction directories if desired. No commit, merge, deployment or database action authorized. Group B not included.
