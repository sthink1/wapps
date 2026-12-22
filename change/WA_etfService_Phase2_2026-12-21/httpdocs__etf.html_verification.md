# httpdocs/etf.html — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `21f74462f6044ad89835155f5e21f206a8d1de7d71c91f2ae47e11efea9e3477`
Final SHA-256: `cdd55b1c8d81cf23c65f102d5a34bfd61bcb1807d22c8ec620bc6d8206923184`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -135,6 +135,16 @@` | Add scoped responsive native dialog styles; existing menu and description styles unchanged. |
| `@@ -175,20 +185,27 @@` | Add outside-data dialog; replace exactly three navigation functions with readiness-checked equivalents, preserve all other navigation and existing WA session/tracking scripts, add etfAccess.js. |

## Structural comparison
- IDs: 0 → 3 distinct. Removed: none. Added: etfRequiredDialog, etfRequiredMessage, etfRequiredTitle.
- Script references: 2 → 3 distinct. Removed: none. Added: js/etfAccess.js.
- Inline event handlers: 8 → 8 distinct. Removed: none. Added: none.
- CSS class values: 6 → 6 distinct. Removed: none. Added: none.
- Inline JavaScript syntax and final unique HTML IDs verified. CSS differences limited to hunks above; unchanged source reconstructed byte-for-byte. Dynamic service controls intentionally relocated to etfService.js.
- Responsive visual rendering and actual browser flows remain Step D; attempted Chromium launch unavailable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
