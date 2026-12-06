# TNNA security upgrade — test evidence (2026-12-04)

## Owner-executed tests (terminal output supplied in conversation)

Windows PowerShell, isolated directory C:\TNNA_Security_Test_2026-12-04, Node 24.22.1, npm 11.19.1.

| Step | Observed result |
|---|---|
| B01 | Isolated manifest and lock copied, correct runtime |
| B02 | 8.6.3 installed; 4 vulnerabilities (from 7) |
| B03.1 | Non-forced audit fix: cross-spawn 7.1.2; 3 vulnerabilities remain |
| B03.3 | Scoped tar and glob overrides; zero vulnerabilities; minimatch 11.0.10 |
| B03.4 | Removed unnecessary glob/minimatch override; 94 packages installed, 95 audited; zero vulnerabilities; full npm ls showed no errors; hashes unchanged |

B03.4 before/after hashes: see SHA256SUMS.txt. `npm ci --ignore-scripts` was the clean install tested, not normal lifecycle-enabled installation. No signed build or deployment performed.

## Independently executed in assistant scratch environment

PASS: exact SHA-256 match of both uploads to owner evidence; parse JSON; compare authoritative original manifest and all lock records; check expected versions, root dependency agreement, registry URL prefixes and SHA-512 integrity format; verify no hasInstallScript flags and no uuid entries; apply each unified diff with git apply and compare final bytes. No external repo was accessed or modified by git apply. ZIP readback verifies every archived entry and operational hashes. No live registry audit, Android build, APK or device test independently executed. 

## Pending Step D (test only)

Confirm test-only endpoint/database and disposable account before any app requests. Verify local Capacitor CLI starts, sync Android, inspect changed files including generated Gradle and assets, and run debug build with verified JBR 21.0.11/Gradle baseline (verify actual versions). Verify launch/UI, permissions, login/verification, refresh rotation, rejected 401 vs offline continuity, logout and representative location/TTS/background function. Use emulator or separate test device/profile, not existing production installation. No release signing or publishing. Any new generated changes must be separately reviewed and preserved/rolled back. Test IDs WA-ENV-001 and WA-NATIVE-001/D10. No full Stage 6 rerun intended.
