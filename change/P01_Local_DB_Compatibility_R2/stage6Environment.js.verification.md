# Exact original-to-final verification — services/stage6Environment.js

Date: 2026-11-30 | P01 R2 | REPLACE

Authoritative baseline: Google Drive My Drive/wonderfulApp/services/stage6Environment.js; bytes verified against owner-supplied Step D hashes for R1. Drive file ID: 1pXyJtQGWLiz9il_cRbNQVoTpOqMHwmxG.

- Original SHA-256: `ce2d426e42dc026e5f0fe386084c4c9279c7242c5f0841bb5f9e25d4eac5653a`
- Final SHA-256: `43dd852ce89a4c4f526ff539cd64432688710b40129607a1abc2816569d1c711`
- Complete unified diff: `change/P01_Local_DB_Compatibility_R2/stage6Environment.js.diff` in this revision's evidence folder.

## Authorized changes and preservation
Rename allowlist and update its comment to reflect local/staging scope; simplify helioTest membership to the same three exact names regardless of mode. Existing non-production identity/TLS checks now cover both new DBs locally. Staging pool=5, local origin and NODE_ENV, production gate and blocklist, connected DB/UTC checks are unchanged. No standalone formatting changes. Existing local pool policy is intentionally unchanged; dbConnection.js still validates positive integer pool size and server startup invokes the guard first. No changes to direct dbConnection imports; this is not a new restriction on standalone scripts.

Owner clarified local access to wapps_production_v2 before production release, and wapps_test_v2, and expressly approved Step B. No additional env variables, access-control features, DB or deployment operations. Local/staging access to production_v2 is an operational restriction after release, not an automatic code restriction. Ordinary staging and production behavior retained.

## Standards and tests
Reviewed root README, WA_FILE_DELIVERY v1.1, Core v1.0, Detailed v0.4.1, decision register D01–D14 and relevant CLAUDE/TechSummary governance; applicable CS-01/02/06/07/09/11/12, WA-ENV-001, WA-PRESERVE-001, WA-REVIEW-001 and D13/D14. Targeted syntax and offline regression tests executed; see test evidence. No UI/SQL changes, no credentials, no network or live DB tests. Runtime available Node v22.16.0; repeat affected tests on owner Node v24.22.1. Prior accepted R1 remains historical evidence, not superseded by an unexecuted owner test.

Rollback: restore exact R1 owner backups of both replacement files, check original hashes, run R1 acceptance tests. No source or environment modified outside isolated working copies.
