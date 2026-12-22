# httpdocs/subscription.html — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `ccb1fff56e153c8df9317d65828e99252be3b8077cc2952a9a4d047bb3ed6ab7`
Final SHA-256: `a2aca7e4dccefe7bb352b89d05db45deda07f4541b158cfb6cadd5be8d754c78`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -311,6 +311,7 @@` | Add ETF to Premium summary. |
| `@@ -326,9 +327,7 @@` | Remove obsolete Diamond-only listing and development prohibition; keep Diamond tier. |
| `@@ -377,6 +376,7 @@` | Add ETF to detailed Premium application list. |
| `@@ -407,10 +407,7 @@` | Replace obsolete Diamond-only detail with inherited membership description; existing fee placeholders and other content maintained. |

## Structural comparison
- IDs: 12 → 12 distinct. Removed: none. Added: none.
- Script references: 0 → 0 distinct. Removed: none. Added: none.
- Inline event handlers: 0 → 0 distinct. Removed: none. Added: none.
- CSS class values: 17 → 17 distinct. Removed: none. Added: none.
- Inline JavaScript syntax and final unique HTML IDs verified. CSS differences limited to hunks above; unchanged source reconstructed byte-for-byte. Dynamic service controls intentionally relocated to etfService.js.
- Responsive visual rendering and actual browser flows remain Step D; attempted Chromium launch unavailable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
