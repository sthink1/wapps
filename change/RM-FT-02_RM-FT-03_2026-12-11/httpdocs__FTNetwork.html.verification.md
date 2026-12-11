# Standard #1 verification — `httpdocs/FTNetwork.html`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1H2B4nYcxSpldDv41yz78f5lhGdfaNFlI/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `c593ef240b39df50189ac4c13eee7a51a02f935d862f8c2e5bf5b0b2588987ca`  
**Final SHA-256:** `881cc7534cf109b714865313603bb5fa9f642d38cba753dc92b9f6a534c8ecaf`  
**Original/final bytes:** 7292 / 7351.  
**Complete diff:** `httpdocs__FTNetwork.html.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Load shared privacy helper before existing page script; update page script query version to match coordinated release. No markup, styling, or other script changes.

## Complete original-to-final difference accounting

1 original lines removed/replaced; 2 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 289–289 | 289–290 | 1 / 2 | Script dependency/cache-version pairing only. Load the existing shared privacy helper before the related page script where absent, or update the already-present script reference. Preserve all other markup, CSS, controls, IDs and visible text. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

Non-script parsed DOM signature (elements, nesting, attributes/classes, nonblank text): identical. 66 non-script elements, 17 ID occurrences, 1 style blocks retained; no changes to CSS, forms, controls or visible text.

**Original scripts:** `https://cdnjs.cloudflare.com/ajax/libs/dompurify/3.4.14/purify.min.js`, `js/inputSanitizer.js?v=20260914-1`, `js/FTNetwork.js?v=20260928-network-jobs`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

**Final scripts:** `https://cdnjs.cloudflare.com/ajax/libs/dompurify/3.4.14/purify.min.js`, `js/inputSanitizer.js?v=20260914-1`, `js/FTPrivacy.js?v=20261211-related1`, `js/FTNetwork.js?v=20261211-related1`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

Only approved script dependency and version changes. Shared helper precedes dependent script.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/FTNetwork.html` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
