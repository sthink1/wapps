# httpdocs/home.html — original-to-final verification

Authority: Google Drive WonderfulAppsRender, etfService branch based on 904fc714f6cdb87f566bd3be5e8324656d98175f, accepted uncommitted Phase 1 where applicable.

Original SHA-256: `436ab3caa3dc1bb8f9bfdf427bd5729c312e0236e1fec1a5230d98ad61c11bd5`
Final SHA-256: `2e835ab848f5511e8bac27fbd1e87a689a698e5db42339aff7cc0744315dca52`

## Full source comparison
Exact forward and reverse patch reconstruction: PASS. Every changed hunk is accounted for below; accompanying unified diff contains all lines changed.

| Original/final line ranges | Diagnosis / authorization and functional impact |
|---|---|
| `@@ -389,13 +389,13 @@` | Share existing Family Tree selector styling with the new ETF selector without changing Family Tree rules. |
| `@@ -737,6 +737,22 @@` | Add dedicated ETF start modal and fixed two destinations plus close. |
| `@@ -771,6 +787,7 @@` | Load new shared readiness utility after existing WA session module. |
| `@@ -1046,6 +1063,29 @@` | Add close/open functions; query readiness, reject stale session, navigate only on readiness, show modal otherwise, fail closed on outage. |
| `@@ -1078,6 +1118,10 @@` | Close ETF modal on backdrop click; existing close logic untouched. |
| `@@ -1089,6 +1133,7 @@` | Extend Escape handling to ETF modal; preserve existing closers. |
| `@@ -1415,6 +1460,8 @@` | Use new ETF readiness dispatch within existing authenticated/entitled click handler; retain existing app-open tracking and Family Tree/other dispatch. |

## Structural comparison
- IDs: 22 → 24 distinct. Removed: none. Added: etfStartModal, etfStartTitle.
- Script references: 1 → 2 distinct. Removed: none. Added: js/etfAccess.js.
- Inline event handlers: 5 → 8 distinct. Removed: none. Added: closeEtfStartModal(), window.location.href='etf.html', window.location.href='etfService.html'.
- CSS class values: 20 → 20 distinct. Removed: none. Added: none.
- Inline JavaScript syntax and final unique HTML IDs verified. CSS differences limited to hunks above; unchanged source reconstructed byte-for-byte. Dynamic service controls intentionally relocated to etfService.js.
- Responsive visual rendering and actual browser flows remain Step D; attempted Chromium launch unavailable.

## Independent functional evidence
See test_evidence.md and etfPhase2.test.cjs / etfUi.test.cjs. 14 grouped tests passed using actual modules, mocked Express registration, simulated SQL/provider/session/DOM; these are not live DB or real-browser results. Original and final comparison, inventory, symbol registration, quote and proxy output equivalence exercised with fixtures. Remaining actual browser, MySQL, entitlement, account isolation and live provider tests are Step D. No test database or authoritative source was changed.

Unexplained source differences: **0**. Overall release acceptance remains pending.
