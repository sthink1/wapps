# install/INSTALL.md — installation documentation verification

Owner approved supporting installation/rollback documentation with FR-01 and FR-02.

| Artifact | SHA-256 |
|---|---|
| Original | 93fbc2837bfa9b4bebd0de0c380ef49175f82f93c028ecac510001b0e3ab10da |
| Final | b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8 |

Only hunk at original 1–3 → final 1–39 prepends current authorized correction instructions: scope, candidate, manifest, baseline and installed checksum checks, manual owner backup/install/sync, focused tests, bounded evidence, restrictions and rollback. Entire prior installer is retained byte-for-byte as a historical suffix under an explicitly nonactive heading. CRLF retained. Forward and reverse patch exactly reconstruct both files. Static test verifies suffix equality. No source or executable behavior changes; documentation is excluded from enhanced structural/functional regression checks under B.1, but full diff/content/hash verified. All test execution, review and release gates explicitly remain separate. No unexplained differences.
