# Verification — TNNA/package.json

**REPLACE** — Owner-approved focused dependency security maintenance, December 4, 2026. No web source, server routes, database, credentials, signing keys, or app source changed. Android generated files are not part of this package; any sync changes must be inventoried and reviewed before commit. Candidate is not approved for production.

## Provenance

Original: authoritative GD `My Drive/wonderfulApp/TNNA/package.json`. Candidate: owner-uploaded exact file from isolated `C:\TNNA_Security_Test_2026-12-04`, matching B03.4 hash.

- Original SHA-256: `8006D1896C254C067B7A00F569D77D1E40CE72A569119B30ED426FC4315AEDA7`
- Final SHA-256: `BF2B83942F0FEBDF6EB4E5609F3719C18D295F5D76788400E78C55B57C4CF902`
- Original bytes: 612; final bytes: 736.
- Complete unified diff: `package.json.diff`. Independently applied to original in disposable directory and confirmed exact final bytes. Both files retain CRLF line endings; no manual reformatting or regeneration.

## Changes

- Pin Android/Core/CLI from ^8.5.2 to 8.6.3; CLI remains devDependency.
- Add scoped overrides: Capacitor CLI tar 8.1.2; rimraf glob 14.0.6. Both cross parent major-version ranges; compatibility unproven. No minimatch override.
- All other parsed manifest fields, including scripts, name, version and engines, identical.

## Verification and residual risk

Independent checks: JSON parsing, expected direct versions and overrides, root lock/manifest dependency alignment, expected patched versions, absence of uuid, exact hashes and reversible diff application. Owner terminal evidence: npm ci --ignore-scripts succeeded, npm audit zero, npm ls --all no reported invalid/missing dependencies, unchanged hashes. Independent live npm audit/build not executed: this environment runs Node 22.16.0/npm 10.9.2 and registry access has not been established. Android build, generated Android changes and device acceptance are pending. Zero npm findings is not a comprehensive security guarantee. See test evidence and INSTALL for rollback.

## Standards

Root README.md; Core Standards v1.0; Detailed Standards v0.4.1 (3A–3C); Decision Register v1.0; WA File Development and Delivery Process v1.1 (Nov 19); CLAUDE.md and TechSummary.md (relevant TNNA and change-control sections); TNNA/capacitor.config.json. Sources retrieved from My Drive/wonderfulApp. Relevant requirements: CS-01 (preservation), CS-11/12 (verification/change control), WA-ENV-001, WA-NATIVE-001, D10 and D14 (native continuity and proportionate evidence). No claim of whole-project standards compliance.
