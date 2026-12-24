# httpdocs/etfActivity.html — original-to-final verification

Owner-approved CD-04-INV-01, December 24, 2026. Exact original matches authoritative WonderfulAppsRender Drive SHA-256. Core CS-06, CS-07, CS-12 and applicable detailed standards; delivery v1.2 §B.1. No D01–D14 policy changes.

- Original: `d2226dc1b4d5ff23caf338b936a6b4179867d1c8a19262bae4a0616525a755a6`
- Final: `c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094`
- Forward/reverse byte-exact diff reconstruction: PASS
- Unexplained differences: zero.

## Complete hunk review (all differences authorized)
- Original 663–669 → final 663–671: new grand priced-cost accumulator, false initial availability flag, report-wide flag for excluded holdings. Grand inventory cost still independent.
- Original 673–679 → final 675–682: separate category priced cost and initially false price-availability flag.
- Original 703–712 → final 706–722: still sum all recorded inventory costs. Only finite numeric current price, total value and change from the existing API contribute to valuation/performance and priced cost; zero numeric values are valid. Record excluded holdings and mark category available when any eligible row exists. Individual rows, cost, share, current price and N/A formatting are unchanged. No value imputation or provider calls added.
- Original 724–731 → final 734–741: percentage denominator becomes priced cost, retaining N/A for zero priced cost or no eligible holdings.
- Original 743–756 → final 753–767: combine priced basis across categories, mark grand available when any category has priced holdings, and use grand priced basis for percentage. All-unpriced categories no longer suppress other categories.
- Original 766–771 → final 777–786: append owner-approved explanatory sentence to existing inventory message if any holding is excluded. Existing incomplete-price warning and error path retained. No new DOM IDs, styles, controls or request paths.

## Structural and functional preservation
All bytes outside the narrow loadInventory function changes are preserved (line endings included). Existing inline JS parses; static HTML/CSS, other functions, script references, page initialization, navigation, form controls, validation, authentication header and routes remain unchanged. Generated row markup and fully priced report output compared exactly with original. Same endpoint and request count. No security boundary, provider logic, schema, sale/purchase, or stored record changes. Cost basis of unpriced holdings remains visible; unlike treating unavailable as zero, missing valuations do not contribute to gain/loss. If a successful fallback produces valid prices for every holding but the existing partial flag remains true, the original warning remains without the new exclusion note.

12 isolated Node VM tests execute the full actual inline JS through its onload handler, stub DOM and JSON API; compare original results, category math, mixed/unpriced categories, weighted return, zero cost and zero value, missing flag, empty/error, refresh and controls. The Chromium launcher existed but its executable was absent; actual browser visual/print check was not performed and is pending owner Step D. No live DB/network or real auth verification.

Rollback using exact owner backup per install/INSTALL.md.
