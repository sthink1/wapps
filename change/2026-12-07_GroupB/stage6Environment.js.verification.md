# services/stage6Environment.js — verification

REPLACE. Approved scope: Group B, production database protection and related offline fixtures.

Baseline: active Google Drive WonderfulAppProduction/services/stage6Environment.js, retrieved in preceding review.

Original SHA-256: `881fdf204a4604b4703d8535df9df310be9d2fc1744533c55a4d36cc7d39dea1`

Final SHA-256: `ec98919c7b67cd28e9faabbfe576734c6fe7afc7ad0afe07cffc6f52c97ed1e8`

## Changes

Remove wapps_production_v2 from the non-production allowlist and correct stale explanatory comments. No changes to production-mode gates, error codes, legacy test allowlist, origins, TLS, pool limits, cookies or connected database verification.

Original line endings preserved. Complete unified diff supplied; applied to exact original and byte-for-byte reconstruction passed. No unrelated formatting changes.

## Impact and checks

Relevant standards: Core change/verification requirements and Detailed Standards environment identity, UTC, safe release and negative tests (see governing documents); server startup loads environment guard before dbConnection and verifies actual database/UTC before listen. Syntax check and targeted offline test suite passed; see test_evidence.md. No real credentials, server, database or hosting used. No claim of live acceptance.

## Rollback

Restore this file from owner pre-install copy or exact baseline; roll back all four together. See installation instructions.
