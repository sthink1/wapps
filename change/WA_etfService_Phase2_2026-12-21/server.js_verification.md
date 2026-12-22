# server.js — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `f404222ee74dc04591b955dbefd36ae4bd4b641aecfb340168d6350008645a5a`
Final SHA-256: `c22b5a486760b2446292a67d48a7e4a8c9a8905189c4d7cf1a2be7dd8b1893ea`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -19,7 +19,7 @@` | Switch Phase 1 single verifier import to generalized service router. |
| `@@ -204,10 +204,15 @@` | Mount authenticated and entitled credential router before ordinary accounting; retain ETF mount, exempt direct provider proxies from provider-specific usage analytics. |

## Structural comparison
- Named functions: 1 → 1. Removed/relocated: none. Added: none.
- Node syntax PASS. Removed/relocated functions and call sites are explained by hunk diagnosis; revised handlers exercised with controlled fixtures where applicable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
