# httpdocs/etfCompare.html — FR-02 verification

**Authorization:** Owner-approved December 25 consolidated Step A; narrowly scoped session cleanup. Original from Drive WonderfulAppsRender, exact CD-07 checksum at a47f4ea.

| Artifact | SHA-256 |
|---|---|
| Original | 987aafcbe6aef25a23609cb5e6cc34befa7738d9baf405529b7a0b7816399c94 |
| Final | a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084 |

## Complete hunk accounting

Ranges include unchanged context. The unified diff contains every changed line, including comments.

| Original → final | Authorized purpose |
|---|---|
| 129–135 → 129–135 | Print Report uses guarded printReport instead of direct window.print; same visible button. |
| 229–237 → 229–239; 239–244 → 241–247 | loadInventorySymbols receives the load-generation/session predicate; suppress both stale success and stale error after await. |
| 271–281 → 274–291 | Update fetch comment; check original page session before network and after response; 401 clears page, controlled reopen message, no replay. Existing safe provider messages and valid request headers unchanged. |
| 288–297 → 298–309; 304–309 → 316–322 | Category loading guards start, fulfilled JSON and catch. Prevent old category response from repopulating options. |
| 348–355 → 361–369 | Add permanent per-document invalidation latch to existing token/logout equality check; TTL and coverage unchanged. |
| 382–403 → 396–448 | Add idempotent invalidatePageSession: reset cache, generations, inventory set, selected investments, current/past/alloc tables, category options, Invest enabled state, amount/totals, summary text, modal visibility and sorted highlights. Add requireCurrentSession, optional safe reopen message. Check session before category validation and first in generation predicate. Pass predicate to cached-path inventory fetch. |
| 437–443 → 482–488 | Pass same predicate to noncached-path inventory fetch. Existing partial-cache rule preserved. |
| 538–545 → 583–591; 567–572 → 613–619 | Remove outdated unchanged comment; guard opening Invest and calculating allocation; calculations unchanged. |
| 602–608 → 649–660 | Add guarded page print function and guard allocation print. Original print template unchanged. |
| 691–696 → 743–749 | Guard Prompt summary modal opening; generation unchanged. |
| 701–715 → 754–770 | Guard clipboard action, suppress late completion messages after invalidation; guard summary printing. |
| 751–761 → 806–817 | Guard sort/order/row refresh before accessing cached state; original category and coverage checks retained separately. |
| 786–796 → 842–857 | Pagehide clears and invalidates document; persisted pageshow still reloads. Add focus, visible-return, beforeprint checks; storage event still reloads after full cleanup. Unrelated storage event and beforeunload behavior retained. |

No other changes. CRLF and end-of-file conventions retained. Forward/reverse unified patch reconstructs both exact files. Structural check: 213 parser markup events, 16 IDs, 4 script elements/references and 13 inline handlers; only Print Report onclick differs. CSS text unchanged. Original named functions retained; three additions invalidatePageSession, requireCurrentSession and printReport. No changed CSS selectors, responsive rules, table columns, labels, layout, routes, asset references, cache TTL, return/ranking or allocation math.

## Functional impact and boundaries

The previous clearCache emptied memory but left rendered rows and modal content. Session mismatch or a 401 now clears all listed data and latches the document until reopening/reload. No global session or storage modifications; no new request, token auto-adoption or provider calls; prior session token is never reused by this invalidated document. Cross-tab storage still reloads. Generation and session checks precede assignment of delayed categories, comparison results and inventory highlights; failures cannot restore prior data. Existing logic for valid cached/uncached results, request coverage, partial warnings, print and clipboard preserved. No polling added: an idle invisible same-tab storage mutation is handled at next observed focus/visibility/action/async/lifecycle event, not instantaneously. Already copied or printed content cannot be revoked; browser-generated artifacts outside this page are not claimed cleared.

## Independent functional evidence

compare.test.cjs evaluates the exact complete embedded script in Node 24.24.0 using a synthetic DOM, fetch/API fixtures, event model, clipboard and print-window stubs. 25/25 cases passed. Original reproduces stale visible rows after same-tab mismatch. Corrected check covers nine interactions, four lifecycle events, cross-tab storage, deferred category/Compare/inventory fetch or JSON, cached inventory success/error, stale load generation, 401, refusal to reactivate old token, normal full request and rendered cell/output equivalence including highlighting, 5/25/5/25 coverage, sorting, Invest/Prompt/clipboard/print calls, partial refetch and safe quota response. See compare.log. HTML structural comparisons and Node --check also passed. Chromium executable missing and MariaDB unavailable in this host; no claim of real-browser layout, print-preview, actual cross-tab event delivery, service-worker integration or real provider calls. Owner's FC-02 real browser verification and scoped independent FR-02 closure remain pending.

**Result:** all feasible package-level checks passed; zero unexplained differences. No claim of full release acceptance.
