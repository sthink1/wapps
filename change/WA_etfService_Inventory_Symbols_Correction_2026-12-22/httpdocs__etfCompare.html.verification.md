# httpdocs/etfCompare.html — verification

December 22, 2026. Authoritative Google Drive WonderfulAppsRender; owner approved Step B, etfService branch.

- Original SHA-256: `76c1ad19ac017470f1e29a60e57686f9ff714716bc9b977a0a5fcf0cca48e01d`
- Final SHA-256: `47f3181e31f5ea2f50fb709c2a2eba442595a0aa64e991c7982b9c5802a6074e`

## Complete original-to-final comparison
Single hunk lines 231–237, line 234 only: change the endpoint literal from /etf/activity/inventory to /etf/activity/inventory-symbols. Exact inverse replacement yields entire original byte-for-byte, including CRLF and all HTML/CSS/JS.
## Structural and functional impact
No HTML element, CSS selector, class or style or script reference change. All embedded JS scripts parsed by Node VM. Existing fetchWithAuth still sends authorization, throws non-success, parses JSON. Existing loadInventorySymbols still converts response.data to normalized uppercase Set; new endpoint returns the same symbol property, no change to null/empty behavior, error warning/reset, sorting, both current and past table rendering, yellow inventory-symbol style, layout or allocation. Calls on cached and fresh loads remain (DB-only instead of provider-dependent), retaining update freshness. The 60-minute client and server cache logic is untouched. No provider API call can result from the new endpoint. Provider market data comparison still requires verified credentials and may consume allowance on cache miss.
Actual browser JS functions executed using DOM/fetch fixture: initial and repeated Load, two highlight tables, normalized symbols, sorting, order change, failure fallback, one comparison request and two new endpoint requests. No live browser screenshot: Chromium executable missing. Previous owner D07-A evidence accepted; real browser targeted regression Step D.

## Verification
Complete diff and exact forward/reverse reconstruction PASS. Zero unexplained differences. See test_evidence.md for actual test outputs, limitations and Step D plan. No authoritative system writes.
