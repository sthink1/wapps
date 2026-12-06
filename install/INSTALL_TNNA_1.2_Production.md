# TNNA 1.2 Production configuration — 2026-12-06

Approved scope: two configuration/link corrections in the pending local merge in C:\AppProjectwDB\WonderfulAppsProduction (main, original HEAD 11fab86, merge source eb92b15). No commit, push, deployment or DB action authorized by this package. Do not modify Test.

| WA-relative path | Action | Merged baseline SHA-256 | Final SHA-256 |
|---|---|---|---|
| `TNNA/public/config.js` | REPLACE | `6A7501804717BBB891082463139A8AB9CF779806D235C615C3594C705EE01EE2` | `F1B4B20135065D3E9D22BA646C23D5B1A5118D6427FDBC1DA1F619DFC18BA054` |
| `TNNA/public/index.html` | REPLACE | `9369495245FB9937CAE29C9A418517F3D6D7ED6353CEF7906CBBFF788C6D08F4` | `0602C8336332E6058FA4D15D72025ACD42CE3C30E7153EF830540F73E6F09D57` |

Extract outside WA. Verify merged baseline hashes using Get-FileHash; stop on mismatch. Preserve owner _COPY backups outside project. Manually copy the two operational files and new change/TNNA_1.2_Production_2026-12-06/ evidence folder. Do not overwrite project install/INSTALL.md; retain this instruction file with extracted package. Check final hashes; sync accepted files manually to Production Google Drive as appropriate. All evidence paths are NEW; do not overwrite unexpected existing files. Exact evidence hashes in SHA256SUMS.txt (manifest excludes itself).

Next: use accepted TNNA dependency lock, npm ci, local cap sync android and Gradle assembleRelease with existing release key, no secrets printed. Verify release APK package/version/signature against existing production APK; ensure packaged config uses production URLs; replace staged debug APK only after verification. Do not push main with debug APK or Test URLs. Check actual release blockers, independent review, DB readiness and backup/rollback before explicit deployment authorization. Preserve accepted tests.

Rollback before deployment: restore owner backups of the two merged files; preserve evidence. These backups contain Test URLs and must not be deployed. If aborting the whole pending merge, owner may use git merge --abort only after preserving any subsequent work. Production rollback reference 11fab86; DB rollback is separate and must be coordinated.
