# Standard #1 verification — `httpdocs/js/FTPersonList.js`

**Finding:** RM-FT-03  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1finStUI-xVkIAAJR0F0zYZKpGyAEbeXU/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `fa7e6ee386fafbddacae0f8bbe6c57e055598110b52457609585410f89243d4c`  
**Final SHA-256:** `32be1cbac09e3a46740520186588303bd5157f0ddebc1c2fa8c55202d2dade55`  
**Original/final bytes:** 11026 / 11234.  
**Complete diff:** `httpdocs__js__FTPersonList.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Reset text and alphabet state and DOM controls; rerender existing data immediately (no person rows), then use the unchanged server reload/error path.

## Complete original-to-final difference accounting

0 original lines removed/replaced; 5 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| insert | after 302 | 303–307 | 0 / 5 | Reset both internal filters and both input/select controls; render the existing initial empty-row state immediately and retain the unchanged server load and error path. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 12 | 12 | None | None | None |
| Handler/listener occurrences | 7 | 7 | None | None | `document.addEventListener('DOMContentLoaded')`, `document.getElementById('refreshBtn').onclick` |
| Express route registrations | 0 | 0 | None | None | None |
| Direct fetch expressions | 2 | 2 | None | None | None |

Original named functions (all retained): `escapeHtml`, `token`, `nameOf`, `dateUS`, `personMatchesFilter`, `personMatchesLetter`, `personShouldDisplay`, `useTree`, `openPerson`, `showSplitNotice`, `renderTreeSections`, `load`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/js/FTPersonList.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
