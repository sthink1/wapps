# Install — Standard #1 documentation, December 10, 2026

Active worktree: WonderfulAppsRender / reviseMore. Latest owner-reported deployed checkpoint f475aeb (screenshot). Baseline hashes below are from current Drive; commit identity not independently verified.

Replace only these two files after checking the originals and retaining owner-controlled _COPY backups outside the package.

| Destination | Action | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `standard/WA_File_Development_and_Delivery_Process.md` | REPLACE | `2401223bc5290737e156a6e1348ac214f15b61e22ba6d2b0917829ae007f5cd7` | `039193efc973503468d7589f35121c8fea97aa86017702f9271642663326bb37` |
| `README.md` | REPLACE | `f34b30eca68f61aea39c0902cca74e455f6232eff991fa49d0b7c0be1541b90a` | `1a04fb903d96c9efecc30acb27153da4b7ccd82003ef14299aae1954a9150b8a` |

Use PowerShell `Get-FileHash -Algorithm SHA256 <path>` for each file before and after copying. Stop on a mismatch. Review the README reference and process B.1, then synchronize only to the active authoritative Drive folder. Rollback: restore the two owner backups and verify original hashes. No application files or database changes; no runtime test, commit, merge or deployment is authorized by this package.
