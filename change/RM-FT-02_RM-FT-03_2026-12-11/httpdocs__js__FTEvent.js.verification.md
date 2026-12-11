# Standard #1 verification — `httpdocs/js/FTEvent.js`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1KhC7UEqpDkleCea6JdREoDg8IzM2mY9D/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `169c9a5b6a5aa86e5367702f99eb0c187e7238ea2d48a038a7e4bd3bcb8148a2`  
**Final SHA-256:** `2e4f5d1e0e30d0d5129bccc8d9ab88908403a3f27423db6fe4cf6628be4737ba`  
**Original/final bytes:** 12293 / 12365.  
**Complete diff:** `httpdocs__js__FTEvent.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Preserve normal Back via shared helper; carry same-Person authorization when returning.
- Initialize shared privacy before any protected data retrieval or mutation control wiring; denial leaves Back available. All existing CRUD and display code unchanged.

## Complete original-to-final difference accounting

1 original lines removed/replaced; 5 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 237–237 | 237–241 | 1 / 5 | Preserve normal Back through the shared helper and initialize authorized focal-Person access before retrieval or enabling protected functionality; denial leaves Back available and stops loading. Existing CRUD, rendering and search functions are unchanged. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 21 | 21 | None | None | None |
| Handler/listener occurrences | 13 | 13 | None | None | `document.addEventListener('DOMContentLoaded')`, `$('backBtn').onclick` |
| Express route registrations | 0 | 0 | None | None | None |
| Direct fetch expressions | 4 | 4 | None | None | None |

Original named functions (all retained): `escapeHtml`, `safeImageUrl`, `$`, `token`, `authHeaders`, `nullable`, `dateUS`, `dateInputValue`, `personName`, `ageAtEvent`, `isDeceased`, `ageClass`, `clearForm`, `fillEdit`, `loadPerson`, `loadEvents`, `renderHistory`, `openHistory`, `closeHistory`, `saveEvent`, `deleteEvent`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/js/FTEvent.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
