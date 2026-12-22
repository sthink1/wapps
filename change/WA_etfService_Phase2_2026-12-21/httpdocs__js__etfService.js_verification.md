# httpdocs/js/etfService.js — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `4dc673c947b1835876030aad92757be3a2728aca9263fac41e1a8cbd8c7f2408`
Final SHA-256: `4b7b4b6826d9f3d44c270962dcded65f71db44394fb368adb9773691230db8ed`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -1,134 +1,191 @@` | Replace Tiingo-only binding/temporary verifier with reusable DB-driven providers rendering, same modal setup and masked input, verification/save/compare/test/replace/remove operations, session-pinned non-replayed mutations, safe text status, generation-based session reset/pagehide/pageshow; preserve Menu button and all provider modals. No raw key is returned or stored on client. Original temporary-only status and verification endpoint intentionally superseded. |

## Structural comparison
- Named functions: 4 → 9. Removed/relocated: restoreSession, showStatus, updateControls. Added: button, clearInputs, node, perform, refresh, restore, sameSession, showProvider.
- Node syntax PASS. Removed/relocated functions and call sites are explained by hunk diagnosis; revised handlers exercised with controlled fixtures where applicable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
