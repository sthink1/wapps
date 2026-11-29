# Installation manifest — PR009 documentation only

Owner manually installs the three new Markdown documents into the existing WA project `docs/` directory, then copies/synchronizes to authoritative Google Drive `My Drive/wonderfulApp/docs/`. No source files are replaced. Destination existence was not checked against authoritative Drive; if a same-name file already exists, stop and compare before overwriting. No automatic installation or production action.

| WA-relative destination | Action |
|---|---|
| `docs/WA_PR009_D05B_Final_Rehearsal_Report_2026-11-28.md` | New (subject to collision check) |
| `docs/WA_PR009_Rollback_PWA_Defect_2026-11-28.md` | New (subject to collision check) |
| `docs/WA_PR009_Continuation_Handoff_2026-11-28.md` | New (subject to collision check) |

Extract ZIP to a temporary directory. Review files and verify SHA-256 against `change/SHA256SUMS.txt` (PowerShell `Get-FileHash -Algorithm SHA256` for each document). Copy only the three `docs/` files to the actual WA project `docs/` directory; retain install/change package evidence separately if desired. Do not copy these into the project root. Rollback: remove only the three newly installed documents if necessary, after confirming they were new and preserving any prior same-name file. No database or application rollback required.

Verification: all three documents are new proposed deliverables, so no original-to-final diff is applicable. No code or authoritative files modified. This packaging does not establish formal release acceptance. Full authoritative README and acceptance matrix were not re-opened in this documentation turn; reconcile before final sign-off.
