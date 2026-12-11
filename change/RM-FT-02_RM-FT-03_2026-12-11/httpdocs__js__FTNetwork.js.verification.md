# Standard #1 verification — `httpdocs/js/FTNetwork.js`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1VbOyOJRiM2b2NLYlF_MnKeS9qY2UZpqk/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `47e7498829cc8af49c919fca467b4744127a3f7c0c4b48e9a6a86acf636b25eb`  
**Final SHA-256:** `c92b55e2067f4c4a6fcfd4a6f78f79031397620bb4b38346eec5837c39256769`  
**Original/final bytes:** 6032 / 6246.  
**Complete diff:** `httpdocs__js__FTNetwork.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Use shared Back helper; initialize focal Person authorization before loading focal data or enabling search. Keep search criteria, result rendering and existing server request unchanged.

## Complete original-to-final difference accounting

3 original lines removed/replaced; 5 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 203–205 | 203–203 | 3 / 1 | Preserve normal Back through the shared helper and initialize authorized focal-Person access before retrieval or enabling protected functionality; denial leaves Back available and stops loading. Existing CRUD, rendering and search functions are unchanged. |
| insert | after 207 | 206–209 | 0 / 4 | Preserve normal Back through the shared helper and initialize authorized focal-Person access before retrieval or enabling protected functionality; denial leaves Back available and stops loading. Existing CRUD, rendering and search functions are unchanged. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 9 | 9 | None | None | None |
| Handler/listener occurrences | 5 | 5 | None | None | `document.addEventListener('DOMContentLoaded')`, `$('backBtn').onclick` |
| Express route registrations | 0 | 0 | None | None | None |
| Direct fetch expressions | 2 | 2 | None | None | None |

Original named functions (all retained): `$`, `token`, `authHeaders`, `escapeHtml`, `personName`, `selectedCriteria`, `clearSearch`, `loadFocalPerson`, `searchNetwork`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/js/FTNetwork.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
