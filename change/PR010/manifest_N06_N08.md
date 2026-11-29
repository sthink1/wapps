# Delivery manifest — N06–N08

All paths are relative to `C:\WA_Rehearsal\PR010` (not the WA repository). Only one replacement. No existing database or firewall modifications.

| Relative destination | Operation |
|---|---|
| `scripts/launch.cjs` | REPLACE |
| `scripts/network-guards.cjs` | NEW |
| `scripts/verify-firewall.ps1` | NEW |
| `install/INSTALL_N06_N08.md` | NEW |
| `change/launch.cjs.diff` | NEW |
| `change/launch.cjs.verification.md` | NEW |
| `change/network_guards_test.cjs` | NEW |
| `change/test_evidence_N06_N08.md` | NEW |
| `change/manifest_N06_N08.md` | NEW |
| `change/SHA256SUMS_N06_N08.txt` | NEW |
| `docs/network_isolation_acceptance.md` | NEW |

The checksum manifest covers every other entry; it does not hash itself. The original launcher remains in the prior ZIP and owner backup; no redundant .original copy is delivered.
