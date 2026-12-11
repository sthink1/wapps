# RM-FT-02 / RM-FT-03 — Independent Step B test evidence

**Date:** December 11, 2026. **Environment:** isolated Linux sandbox, Node.js 22.16.0, no WA database, live authentication, email, R2, staging or production access. Owner target remains Node 24.22.1. All operational candidates retain CRLF. The exact JS candidate bytes were executed, not rewritten copies.

## Executed results

- Seven JavaScript files: `node --check` PASS (six browser files plus `routes/ftPrivacy.js`).
- 33/33 Node test cases PASS, including multiple subconditions. Actual delivered page handlers and privacy helper executed with synthetic DOM/storage/API fixtures; actual candidate server privacy middleware executed with synthetic database/verified-administrator fixtures. Fixture tests do not certify browser UI, real server integration or live database behavior.
- Twelve original-to-final unified diffs: checked and applied using `git apply` in disposable scratch directories, exact final bytes matched, reverse patch reconstructed exact original bytes. No authoritative Git workspace was modified.
- Seven JavaScript structural inventories: all original named functions, direct fetch expressions, existing event-handler keys and route registrations retained. Intentional function/handler edits documented individually.
- Five HTML structural comparisons: non-script DOM, IDs, CSS and existing non-affected script references preserved. Added helper script order and updated cache versions verified.
- The existing F04 permanent picture instruction and alert, restored Add/Delete modal functions and private picture access were specifically preserved. Actual private picture request/header and Add/Delete modal handlers were exercised in the isolated fixture. No picture uploads or deletions were performed against R2.

## Limitations and unresolved items

A Playwright/Chromium offline browser attempt was initiated with synthetic route interception. Managed Chromium denied the synthetic localhost page with `net::ERR_BLOCKED_BY_ADMINISTRATOR` before execution. Do not interpret the isolated VM cases as real-browser tests; no attempt was made to bypass the managed browser policy. Actual back/forward-cache lifecycle, navigation/referrer behavior, render appearance, PWA cache behavior, login and expiration under Node 24.22.1 require owner acceptance. Native browser Back without a cached document or explicit app Back may require a new key, as may a >30-second transit, changed bearer, or a changed/alias Tree code; this is a fail-closed fallback. The server's existing 20-minute capability expiry is unchanged; no automatic retry/replay of mutations. The exact original same-page Networking failure was not independently reproduced in a live browser; the new pre-open revalidation handles valid and expired capability cases in fixtures.

Source review identified a separate possible Favorite Pets initialization-order issue: the independent `FTPets.js` DOMContentLoaded listener loads before the asynchronous Person privacy initialization completes. This file is outside the specifically approved Contact/Event/Networking/Refresh scope; not changed or live-tested. Preserve as a separate potential finding if observed. Deferred One Tree findings, iPhone picture test, D08 cleanup and external Charter delivery issue remain separate. No release authorization is implied.

## How to rerun

From the extracted ZIP root (or installed development project root), with Node available:

```powershell
node --test change/RM-FT-02_RM-FT-03_2026-12-11/functional.test.cjs
```

The harness reads source files from the current project directory (`WA_TEST_ROOT` can explicitly select an extracted candidate). No network or database operations are performed. Expected: 33 tests, 33 passes, zero failures. It uses synthetic keys, people and accounts, not real credentials or personal data.

## Actual TAP output

```text
TAP version 13
# Subtest: initial private Person authorization applies to picture/contact/event and preserves modals
ok 1 - initial private Person authorization applies to picture/contact/event and preserves modals
  ---
  duration_ms: 33.50668
  type: 'test'
  ...
# Subtest: Contact same-Person continuation and explicit Back on fresh Person document
ok 2 - Contact same-Person continuation and explicit Back on fresh Person document
  ---
  duration_ms: 8.995173
  type: 'test'
  ...
# Subtest: Event same-Person continuation, history modal, and explicit Back
ok 3 - Event same-Person continuation, history modal, and explicit Back
  ---
  duration_ms: 9.266333
  type: 'test'
  ...
# Subtest: Networking modal revalidates current private capability and reads profile
ok 4 - Networking modal revalidates current private capability and reads profile
  ---
  duration_ms: 2.395447
  type: 'test'
  ...
# Subtest: Search Networking page and request carry capability, Back retains access
ok 5 - Search Networking page and request carry capability, Back retains access
  ---
  duration_ms: 7.385149
  type: 'test'
  ...
# Subtest: Expired same-page Networking access requires new key
ok 6 - Expired same-page Networking access requires new key
  ---
  duration_ms: 2.670531
  type: 'test'
  ...
# Subtest: Expired related-page server capability cannot grant access even if handoff is fresh
ok 7 - Expired related-page server capability cannot grant access even if handoff is fresh
  ---
  duration_ms: 4.100354
  type: 'test'
  ...
# Subtest: Expired handoff transit window, even while server capability remains valid
ok 8 - Expired handoff transit window, even while server capability remains valid
  ---
  duration_ms: 3.493139
  type: 'test'
  ...
# Subtest: Different private Person cannot consume same-Person handoff
ok 9 - Different private Person cannot consume same-Person handoff
  ---
  duration_ms: 5.459785
  type: 'test'
  ...
# Subtest: Wrong destination cannot consume related-page capability
ok 10 - Wrong destination cannot consume related-page capability
  ---
  duration_ms: 3.621993
  type: 'test'
  ...
# Subtest: One-use handoff is not reusable on reload or direct reopen
ok 11 - One-use handoff is not reusable on reload or direct reopen
  ---
  duration_ms: 4.607427
  type: 'test'
  ...
# Subtest: Another account cannot use prior handoff
ok 12 - Another account cannot use prior handoff
  ---
  duration_ms: 3.004844
  type: 'test'
  ...
# Subtest: Legacy Person List entry handoff remains supported
ok 13 - Legacy Person List entry handoff remains supported
  ---
  duration_ms: 3.844178
  type: 'test'
  ...
# Subtest: Public Person and verified admin related pages do not prompt or attach capability
ok 14 - Public Person and verified admin related pages do not prompt or attach capability
  ---
  duration_ms: 3.819411
  type: 'test'
  ...
# Subtest: Back-forward cached page revalidates and consumes handoff before redisplay
ok 15 - Back-forward cached page revalidates and consumes handoff before redisplay
  ---
  duration_ms: 3.848104
  type: 'test'
  ...
# Subtest: Expired cached page remains hidden and reloads rather than displaying stale private data
ok 16 - Expired cached page remains hidden and reloads rather than displaying stale private data
  ---
  duration_ms: 2.88897
  type: 'test'
  ...
# Subtest: Capability is not sent to external origins, non-Family Tree paths, or changed account; redirects fail closed
ok 17 - Capability is not sent to external origins, non-Family Tree paths, or changed account; redirects fail closed
  ---
  duration_ms: 5.204656
  type: 'test'
  ...
# Subtest: Contact actual save/delete handlers retain authorized mutation headers
ok 18 - Contact actual save/delete handlers retain authorized mutation headers
  ---
  duration_ms: 3.814162
  type: 'test'
  ...
# Subtest: Event actual save/delete handlers retain authorized mutation headers
ok 19 - Event actual save/delete handlers retain authorized mutation headers
  ---
  duration_ms: 6.659186
  type: 'test'
  ...
# Subtest: Networking save/delete handlers retain capability and existing requests
ok 20 - Networking save/delete handlers retain capability and existing requests
  ---
  duration_ms: 2.998595
  type: 'test'
  ...
# Subtest: Refresh clears both filters and controls, reloads, retains count/Tree and displays no rows
ok 21 - Refresh clears both filters and controls, reloads, retains count/Tree and displays no rows
  ---
  duration_ms: 2.920878
  type: 'test'
  ...
# Subtest: After Refresh, normal letter selection and text-filter precedence are preserved
ok 22 - After Refresh, normal letter selection and text-filter precedence are preserved
  ---
  duration_ms: 1.668553
  type: 'test'
  ...
# Subtest: Server search privacy gate rejects private focal without capability
ok 23 - Server search privacy gate rejects private focal without capability
  ---
  duration_ms: 2.62983
  type: 'test'
  ...
# Subtest: Server search accepts valid focal capability without granting full disclosure of other Persons
ok 24 - Server search accepts valid focal capability without granting full disclosure of other Persons
  ---
  duration_ms: 1.791828
  type: 'test'
  ...
# Subtest: Server search rejects expired, wrong-Person, and wrong-user capabilities
ok 25 - Server search rejects expired, wrong-Person, and wrong-user capabilities
  ---
  duration_ms: 2.175185
  type: 'test'
  ...
# Subtest: Server search public focal and verified administrator remain permitted
ok 26 - Server search public focal and verified administrator remain permitted
  ---
  duration_ms: 1.251044
  type: 'test'
  ...
# Subtest: Server search still rejects unrelated Person and unauthorized Tree
ok 27 - Server search still rejects unrelated Person and unauthorized Tree
  ---
  duration_ms: 1.535452
  type: 'test'
  ...
# Subtest: Server search route variants and HEAD also enforce privacy
ok 28 - Server search route variants and HEAD also enforce privacy
  ---
  duration_ms: 1.64775
  type: 'test'
  ...
# Subtest: Existing picture, contacts, event and network Person-path privacy checks remain effective
ok 29 - Existing picture, contacts, event and network Person-path privacy checks remain effective
  ---
  duration_ms: 2.879185
  type: 'test'
  ...
# Subtest: Wrong Tree or malformed handoff is consumed without granting access
ok 30 - Wrong Tree or malformed handoff is consumed without granting access
  ---
  duration_ms: 9.075154
  type: 'test'
  ...
# Subtest: Unapproved navigation destination is rejected; unrelated Back stages no capability
ok 31 - Unapproved navigation destination is rejected; unrelated Back stages no capability
  ---
  duration_ms: 3.843798
  type: 'test'
  ...
# Subtest: Request-object explicit capability precedence and redirect refusal remain intact
ok 32 - Request-object explicit capability precedence and redirect refusal remain intact
  ---
  duration_ms: 2.979717
  type: 'test'
  ...
# Subtest: Refresh uses newly retrieved server count and clears a letter-only selection
ok 33 - Refresh uses newly retrieved server count and clears a letter-only selection
  ---
  duration_ms: 1.3947
  type: 'test'
  ...
1..33
# tests 33
# suites 0
# pass 33
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 232.287335
```
