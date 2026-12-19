# FTAncestor.html — Standard #1, Section B.1 verification
December 19, 2026 | reviseMore | RM-UI-01 | Step B

## Authority and exact file identities
- WonderfulAppsRender Google Drive httpdocs/FTAncestor.html, ID 11ycZz4TCiEkbLCGZ8m8gIXEkQWS2_0AC, last modified 2026-12-08T22:52:20.920Z. Metadata rechecked before revision.
- Original: 10,220 bytes, SHA-256 f808fda97ad993a0f6584ef772b31ead9bc091c27f088cf1ecbed6a13a66c19d.
- Final: 10,213 bytes, SHA-256 6e5a9e4e6b573ab94cf6ecbc67473ba7362b6a569c87c0f9373c57693690d7b7.
- Scope approved: change the existing FAMILY TREE navigation button caption to MENU.

## Every original-to-final difference and justification
One hunk at line 83: visible text FAMILY TREE becomes MENU to identify its existing Family Tree menu destination. The actual button type and onclick remain byte-identical (window.location.href='FamilyTree2.html'). No CSS change, no attribute change, no new navigation, no JS change. The shorter text may reduce the natural button width; existing style, spacing and order retained. CRLF and original final-newline state preserved. Zero unexplained differences.

## Complete structural and functional impact comparison
Exact reversed text replacement reconstructs original bytes. The delivered unified diff applies forward and backward with exact byte equality. Full parsed HTML tree serialization matches after restoring only the original button text: all ancestors, descendants, attributes, CSS, scripts, IDs, sections/tables/columns and labels unchanged. Original and final actual inline onclick independently executed in a fresh Node VM; both set window.location.href to FamilyTree2.html. Authoritative destination file exists and title is Wonderful Apps - Family Tree Menu.

| Area | Comparison and disposition |
|---|---|
| MENU | New visible caption only. Native button remains type=button, same click handler. Shorter accessible name follows visible text. |
| BACK | Same button ID, type, text and CSS; actual external FTAncestor.js uses backBtn ID, unchanged handler choosing history.back or FTPerson.html fallback. |
| Ancestor data/rendering | Exact unchanged markup, generation IDs, API/script references and CSS. Reviewed FTAncestor.js: same authorization guard, ancestor API, selected cousin generation, counts/rows/rendering and scroll synchronization; no reference to either navigation caption as selector. |
| Person/tree controls and privacy | Unchanged elements/scripts; FTAncestor.js wires .person-link and .tree-link:not(:disabled), not navigation caption. No new security or privacy behavior. |
| Other page layout and scripts | Full equivalence except one text node; width of text-sized menu button may shrink as intended. Footer, style, tracking and platform references unaffected. |

Dependency snapshot SHA-256: FTAncestor.js de69d0cbcf2ef8c465ac61ec3ef5eac206f26f02ede10d21af841b2e77dcbe81; FamilyTree2.html cb6de9306b03bc60c708672f3cb7c9dff1bd70c6941966125fa4c598549205bb; wa-buttons.css 46a4466fa4959fd6441735ebbe96a9549960ee7737dde59d90c8060cf570c311. Read-only dependency examination, not modified or delivered.

## Independent tests, limitations and findings
PASS exact one-change structural comparison, byte/diff reversibility, source hashes, original/final handler execution and destination-file check. No actual rendered page or browser navigation: system Chromium executable missing, Playwright browser unavailable. Real browser label, MENU destination after click, and preserved neighboring BACK control are targeted Step D acceptance. No live ancestor data retrieval or independent requalification of privacy, tree data or authorization systems; no specific reason to repeat accepted tests. No new finding within approved revision. All earlier deferred issues preserved.
