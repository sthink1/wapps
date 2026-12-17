# RM-WT-02 — Independent Step B test evidence
Date: December 17, 2026. Isolated scratch, Node v24.24.0; original authority hash f3a5a1dd3596fbc550134a9d62035154edf9b5ddd8f2075f2c56aca871a69481; final 9410c1a5a7f954f42cec2f4b871542319a2454ff9f94064d00f66169d097d2c0. No real API/DB calls. Source portions (Delete block, HTML escape helper, auth wrapper, actual render and closeAllModals functions) run unmodified from each source in VM. Original duplicate handler captured by property assignment count; source tests verify final one. Mock WA.api.request captures method/path/body/headers and simulates response; it does not certify actual server security or transaction. Fixture dates/IDs are synthetic.

Executed structural assertions: complete HTML events equal (663); seven script elements, one inline script changed; both whole inline scripts passed Node syntax check; same bytes outside Delete block; four approved substitutions reversed to original; independent git apply forward/reverse succeeded in private scratch; source SHA-256 verified.

Run harness from extracted package with owner original backup:
```powershell
$env:TZ = 'America/New_York'
node .\change\test_delete.cjs <original-backup-path> .\httpdocs\Weights.html
```
Repeat with UTC, Pacific/Honolulu and Pacific/Kiritimati. No backend connection.

Complete output (New York; includes successful reproduction of baseline defects and corrections):
```
PASS 1 baseline reproduces observed toISOString failure; revised opens blank, resets stale values/errors and closes other modals
PASS 2 both missing rejected, no DELETE or refresh
PASS 3 start missing rejected, no DELETE or refresh
PASS 4 end missing rejected, no DELETE or refresh
PASS 5 reversed range rejected, no DELETE or refresh
PASS 6 before lower boundary rejected, no DELETE or refresh
PASS 7 after upper boundary rejected, no DELETE or refresh
PASS 8 both before lower boundary rejected, no DELETE or refresh
PASS 9 both after upper boundary rejected, no DELETE or refresh
PASS 10 noncanonical input rejected, no DELETE or refresh
PASS 11 five-digit year rejected, no DELETE or refresh
PASS 12 original boundary bug reproduced: outside range actually reaches synthetic API
PASS 13 inclusive earliest/leap day request/response/refresh differential parity
PASS 14 inclusive latest/fall DST transition request/response/refresh differential parity
PASS 15 exact complete bounds request/response/refresh differential parity
PASS 16 spring DST transition and offscreen interior record request/response/refresh differential parity
PASS 17 valid range without matching rows, existing server error path request/response/refresh differential parity
PASS 18 successful modal flow: one DELETE, success alert, close, actual refresh with remaining newest-first rows and unchanged group/weight calculations
PASS 19 filtered-result boundaries enforced, not viewport position
PASS 20 no bounds: preserve owner-approved ability to submit a range; synthetic server may reject
PASS 21 HTTP 400 error parity; modal stays open, no refresh or simulated deletion
PASS 22 HTTP 401 error parity; modal stays open, no refresh or simulated deletion
PASS 23 HTTP 403 error parity; modal stays open, no refresh or simulated deletion
PASS 24 HTTP 404 error parity; modal stays open, no refresh or simulated deletion
PASS 25 HTTP 423 error parity; modal stays open, no refresh or simulated deletion
PASS 26 HTTP 500 error parity; modal stays open, no refresh or simulated deletion
PASS 27 network rejection behavior parity, no refresh or simulated deletion
PASS 28 success:false behavior parity, no refresh or simulated deletion
28/28 PASS in America/New_York (Node VM, synthetic DOM/API only)
```

Other timezone executions:
```
28/28 PASS in UTC (Node VM, synthetic DOM/API only)
28/28 PASS in Pacific/Honolulu (Node VM, synthetic DOM/API only)
28/28 PASS in Pacific/Kiritimati (Node VM, synthetic DOM/API only)
```
Total: 112/112 scenario executions. Each case ran in all four timezones, including inclusive leap day and DST transitions. PASS for baseline defects denotes successful reproduction, not baseline correctness. The active original and revised code paths were compared for valid requests, auth/response failures, no bounds, and refresh. Explicit assertions cover deliberate blank fields, no error, rejected cases make zero requests, valid cases submit exactly one request with unchanged JSON/header semantics, actual post-delete renderer maintains newest-first and chronological deltas.

Browser limitation: Playwright attempted Chromium launch, blocked because /usr/lib/chromium/chromium does not exist; bundled browser absent. No real browser layout, native date field, full-page initialization, live database/auth/PWA tests run. Local acceptance instructions provided in install/INSTALL.md. See separate verification report for full impact/limitations and outstanding dispositions.

Archive verification: final ZIP integrity, exact member allowlist, byte-for-byte extracted source/evidence comparisons, SHA256SUMS validation, and rerun harness against exact extracted replacement in all four timezones. No unexamined replacement files.
