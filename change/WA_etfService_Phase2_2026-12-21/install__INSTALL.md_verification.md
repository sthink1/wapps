# install/INSTALL.md — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `4b9c4eac94736821fa3425db2fdfe927b3f432f9512685662ef96c3c6e03e7d6`
Final SHA-256: `b6c08aa48608605fe4b99131e40cde2c408def591e4551d1ec19462b2c092ef6`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -1,10 +1,78 @@` | Replace previous Phase 1 correction instructions with new Phase 2 installation/backup/verification, test-only SQL authorization boundary, key setup, and rollback. Prior Phase 1 delivery and evidence remain unchanged. |

## Structural comparison
- Documentation only; enhanced operational structural checks not applicable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
