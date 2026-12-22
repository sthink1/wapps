# routes/etf.js — verification

December 22, 2026. Authoritative Google Drive WonderfulAppsRender; owner approved Step B, etfService branch.

- Original SHA-256: `1c45e52892ded61fe6bcf96e4ed29612577c436eb6d29183c4754d63b7cdd270`
- Final SHA-256: `6064abd5d0679ad90ba1d70cebbf9563d265268c2c87eed8f1813cc77a565200`

## Complete original-to-final comparison
One hunk, original lines 888–893 → final lines 888–927. The existing separator is retained; 34 lines inserted before the full inventory route. No other line or line-ending changed.
- New comments specify the approved read-only endpoint and absence of provider prices.
- GET registration retains route-level auth; the existing server-level web authentication, requireAppAccess('etf_investing') and no-store apply before routes. Unlike full inventory, there is deliberately no requireProviderReadiness gate: only user-owned database records, no provider service. Existing ordinary API_CALL tracking remains via the unchanged server mount.
- Read req.user.userId only, never supplied userId; parameterized WHERE a.UserID = ?. Join by symbol/category ID plus respective owner equalities. The owner equalities guard against cross-owner inconsistent rows; for valid owned records they preserve the existing inventory's grouping. Group by symbol ID, category ID and symbol, equivalent for positive holding membership to the original full-inventory grouping (the omitted names, date and category label are determined by the IDs). Don't impose symbol's current category on historical activity. Keep separate category groups before DISTINCT, so a positive balance in one group remains included even if another group has a negative balance; exactly matches existing highlighting based on the full inventory rows. The existing two COALESCE SUM formulas subtract SELL from BUY and retain only positive holdings; SELECT DISTINCT emits only symbol, deduplicated; ORDER BY stable symbol ordering. No query to any token table, no API key, prices, transaction details, writes or provider function calls. withTransaction follows the existing read-handler convention. Empty rows return success/empty array. 
- Success envelope matches existing consumer; bounded generic 500 response and fixed log string do not disclose DB internals. No new module imports or global state.
- Separator restores the original full inventory comment/route; the pre-existing registration with auth and requireProviderReadiness, original SQL, pricing, fallback, calculations, error handling, exports and every other function are byte-identical when the one inserted block is removed. No new schema/index or changes to existing routes.
## Structural and functional impact
Source structure comparison by exact removal of inserted block, route registration signatures, Node syntax, real SQL executed on an isolated SQLite test schema with analogous columns, actual original and final full Inventory route outputs for controlled valid records. MySQL actual-engine acceptance remains Step D; SQLite tests do not establish MySQL-specific DECIMAL or collation behavior. Authoritative dump used December 21 SHA-256 70a864946c602d15eaddf1e26898c2c112769847cdd8b60f67fd1b81cfbf2669; Shares DECIMAL(15,6), BUY/SELL enum, IDs and UserID fields inspected. Owner confirmed this was the refresh baseline, then added two unrelated provider tables. No DB changes or live queries.
Server mount was independently read and hash-matched previously (SHA-256 c22b5a486760b2446292a67d48a7e4a8c9a8905189c4d7cf1a2be7dd8b1893ea), unchanged. Actual HTTP gate evidence from Phase 2 accepted; this route's real HTTP 401/200/no-store must be tested in Step D. Deferred lower-membership test retained.

## Verification
Complete diff and exact forward/reverse reconstruction PASS. Zero unexplained differences. See test_evidence.md for actual test outputs, limitations and Step D plan. No authoritative system writes.
