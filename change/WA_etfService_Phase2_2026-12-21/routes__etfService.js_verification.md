# routes/etfService.js — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `0aa3b4bde76c2d5e885931495e1452f9d5cf1efdcd5b5d85437de3324de3ba6f`
Final SHA-256: `3239c7d197faf0089940439f3421a82afadd3ec910fe0fa03c1005825dd5294f`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -1,132 +1,67 @@` | Replace Tiingo-only verification handler with reusable credential-management router. Transfer fixed endpoint verification, timeout, bounded JSON, strict success/rejection parsing and provider response suppression to etfCredentials.js; retain authenticated web session, canonical Origin, no-store, strict JSON input, five attempts/minute, bounded in-flight/active users, cleanup and no provider usage analytics. New status and four management actions; verify-only endpoint intentionally superseded by verify-and-save. |

## Structural comparison
- Named functions: 3 → 1. Removed/relocated: createTiingoVerifier, readSmallJson, verifyTiingo. Added: createEtfServiceRouter.
- Node syntax PASS. Removed/relocated functions and call sites are explained by hunk diagnosis; revised handlers exercised with controlled fixtures where applicable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
