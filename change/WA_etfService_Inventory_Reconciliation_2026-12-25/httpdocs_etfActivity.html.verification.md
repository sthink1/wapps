# httpdocs/etfActivity.html — Option A original-to-final verification

Owner-approved focused Step A, December 25, 2026. Authoritative original retrieved as exact raw bytes from Google Drive WonderfulAppsRender (file ID 1xY1vd86zi_jm_iBuJ3oqbmURZK9amDPd; modified 2026-12-24T18:44:15.940Z; 45,601 bytes). SHA-256 matched CD-04-INV-01 accepted delivery. GitHub current etfService file blob d5046a7d1d9770f4fe2340b2686fffc00cca81ed matches December 24 content. Production November 29 (2bc3def), current main/904fc71, and fc3b2ce have identical content outside loadInventory; this is not a whole-file restoration of November 29's mathematically inconsistent partial aggregation.

| Artifact | SHA-256 |
|---|---|
| Original | c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094 |
| Final | ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5 |

## Complete changed-line/hunk accounting

All ranges include unchanged context; no edits outside the complete loadInventory function. The unified raw diff is authoritative for every line.

| Original → final hunk | Classification, rationale and preservation |
|---|---|
| 651–657 → 651–657 | Approved reason-neutral partial provider notice: data availability rather than limits alone. Empty-inventory message and conditional result.partial remain. |
| 660–682 → 660–680 | Replace partial-priced cost/change accumulators and any-price flags with full-coverage flags initially true. Cost/value accumulators remain. Add local displayCents helper using existing fmt to match rendered currency rounding; whitespace alignment changes within revised declarations only. |
| 707–721 → 705–716 | Full recorded cost continues accumulating independently; valid finite current price, value, change, and cost required for each row. Missing or nonnumeric valuation latches category incomplete, never restored by a later priced row. Retain per-security markup and formula byte-for-byte; no invented zero pricing. |
| 732–741 → 727–739 | Derive category dollar change from displayed cost/value cents, not separately summed rounded returns, and percent from same cost basis. This ensures exact per-line reconciliation even at fractional-cent average-cost precision. Zero displayed cost gives N/A percent. Neutral class for unknown performance; valid gains/losses keep original colors. |
| 743–767 → 741–766 | Category monetary cells show N/A when incomplete. Valid categories unaffected. Grand totals aggregate raw recorded costs and priced values, with completeness false if any category incomplete; derive grand change and percent from grand displayed currency cents. This replaces partial-priced denominator. No partial value or change displayed as entire inventory. |
| 769–784 → 768–783 | Grand valuation/performance cells gated by complete valuations. New explanatory message when incomplete identifies possible discontinued security, provider limits or temporary data issue without assigning an unverified cause. Previous partial warning remains neutral when a fallback returned all valid prices. No other message, error or print control changed. |

No unrelated formatting change. CRLF preserved. Forward/reverse exact byte reconstruction passes. The intentional cent-rounding decision may change a fully priced subtotal's reported change by one cent or percentage rounding by a displayed hundredth or more for very small cost bases; numerical displayed cost, value, change and percent now agree by design. Raw category/grand aggregation remains unchanged; rounded individual or category amounts are not substituted for raw sums in grand aggregation, so ordinary cross-row rounding differences remain possible. All holdings' recorded cost is retained. The backend contract supplies numeric inventoryCost, totalValue, currentPrice and changeAmount (or null unavailable price/value/change); no changes to provider handling, backend, input record, database, or individual row display. Invalid/nonfinite quote fields do not qualify for numerical complete totals. No financial investment recommendation or actual transaction.

## Structural and functional preservation

Actual comparison: 316 HTML parser events, 48 IDs, 35 inline handlers, 30 named functions identical. Entire bytes outside loadInventory identical, including CSS (print), external script refs, purchases, sales, transaction list, other reports, navigation, auth and date logic. Per-row rendered markup exact. Node syntax check passes. Single GET /etf/activity/inventory with existing fetchWithAuth unchanged; category loading and auth header unchanged. No new network or provider calls. Report-level only; no new security boundary, database migration, credential change or schema impact.

Inspect installed FR-01/FR-02 route evidence: unchanged routes/etf.js (SHA 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1) returns null unavailable quote and numeric inventoryCost, totalValue, changeAmount; route also sets partialResult on provider failure or missing price. Report logic distinguishes valid fallback from incomplete valuation; it never diagnoses delisting from null alone. No need to access a dump or database for this frontend-only task.

18/18 actual inline JS tests with synthetic DOM and JSON stub, including equivalent complete cent-valued report and exact requests, one/multiple missing categories, all missing, zero cost/value, fractional-cent reconciliation, bad quote data, refresh/empty/error behavior and unchanged Print click. Print action is simulated, not browser layout. Actual Chromium launcher unavailable (executable missing), so owner real browser and print-preview acceptance is pending. No live DB, provider or token use. The reported test-only five-holding arithmetic is recreated offline with generic synthetic symbol identifiers.

**Disposition:** PASS all feasible package-level B.1 comparisons and isolated tests. Zero unexplained differences. Owner Step D and bounded independent assessment pending; no release authorization.
