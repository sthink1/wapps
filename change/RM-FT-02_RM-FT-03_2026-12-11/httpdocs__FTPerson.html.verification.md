# Standard #1 verification — `httpdocs/FTPerson.html`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1yMJX_ebbUgpB5ccezkJAkUqyToXcPXnb/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `04365848417bb6c1aa0891338090141c7732d04de80482f14eb4b4d8b3b8f1e6`  
**Final SHA-256:** `84ed02e73d872c448e3a45c0ad34e0f7c9dce81f1e03423a0f7e5fe3361c9697`  
**Original/final bytes:** 33020 / 33019.  
**Complete diff:** `httpdocs__FTPerson.html.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Update only the two affected script cache-version references; retain all HTML and CSS, including F04 instruction.

## Complete original-to-final difference accounting

2 original lines removed/replaced; 2 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 1367–1367 | 1367–1367 | 1 / 1 | Script dependency/cache-version pairing only. Load the existing shared privacy helper before the related page script where absent, or update the already-present script reference. Preserve all other markup, CSS, controls, IDs and visible text. |
| replace | 1369–1369 | 1369–1369 | 1 / 1 | Script dependency/cache-version pairing only. Load the existing shared privacy helper before the related page script where absent, or update the already-present script reference. Preserve all other markup, CSS, controls, IDs and visible text. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

Non-script parsed DOM signature (elements, nesting, attributes/classes, nonblank text): identical. 405 non-script elements, 140 ID occurrences, 1 style blocks retained; no changes to CSS, forms, controls or visible text.

**Original scripts:** `https://cdnjs.cloudflare.com/ajax/libs/dompurify/3.4.14/purify.min.js`, `js/inputSanitizer.js?v=20260914-1`, `js/FTPets.js?v=20261011-1`, `js/FTPrivacy.js?v=20261012-entryfix1`, `js/FTPictures.js?v=20261210-picture2`, `js/FTPerson.js?v=20261210-picture2`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

**Final scripts:** `https://cdnjs.cloudflare.com/ajax/libs/dompurify/3.4.14/purify.min.js`, `js/inputSanitizer.js?v=20260914-1`, `js/FTPets.js?v=20261011-1`, `js/FTPrivacy.js?v=20261211-related1`, `js/FTPictures.js?v=20261210-picture2`, `js/FTPerson.js?v=20261211-related1`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

Only approved script dependency and version changes. Shared helper precedes dependent script.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/FTPerson.html` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
