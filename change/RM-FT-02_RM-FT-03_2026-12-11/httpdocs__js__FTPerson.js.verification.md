# Standard #1 verification — `httpdocs/js/FTPerson.js`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1TDfL95wvDUxhHqRCqjzpW48izIaEF0t1/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `5defbb38f6bb5986aa86fe1581ad96a29c92ee444c9fb4885ecf77d3e71ba8db`  
**Final SHA-256:** `7b7a195a7b816ab141b0a282cbe5b2c0a795ed4d5b1f60ea54a36223140de440`  
**Original/final bytes:** 59203 / 59384.  
**Complete diff:** `httpdocs__js__FTPerson.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Use the shared continuation for Contact, Event, Search Networking only; preserve all other navigation.
- Wait for restored private-page validation before refreshing counts.
- Recheck privacy before opening same-page Networking modal; leave all deceased guards and load/save/delete handlers unchanged.
- Replace equivalent Search Networking URL construction with shared navigateTo; preserve PersonID and Tree code.

## Complete original-to-final difference accounting

9 original lines removed/replaced; 9 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| insert | after 1207 | 1208–1211 | 0 / 4 | Delegate only the three approved related destinations; keep existing URL navigation for all other pages. |
| replace | 1261–1261 | 1265–1265 | 1 / 1 | Wait for the shared private-page restore validation before the existing contact/event/network count refresh. |
| insert | after 1267 | 1272–1272 | 0 / 1 | Wait for the shared private-page restore validation before the existing contact/event/network count refresh. |
| replace | 1594–1594 | 1599–1599 | 1 / 1 | Revalidate the same-Person privacy capability before opening Networking, with original deceased guard and modal/error behavior retained. |
| insert | after 1595 | 1601–1601 | 0 / 1 | Revalidate the same-Person privacy capability before opening Networking, with original deceased guard and modal/error behavior retained. |
| replace | 1608–1614 | 1614–1614 | 7 / 1 | Replace equivalent Search Networking navigation with the shared same-Person handoff, retaining PersonID and FamilyTreeCode. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 56 | 56 | None | None | `navigateTo` |
| Handler/listener occurrences | 51 | 51 | None | None | `window.addEventListener('pageshow')`, `document.addEventListener('DOMContentLoaded')`, `networkBtn.onclick`, `searchNetworkingBtn.onclick` |
| Express route registrations | 0 | 0 | None | None | None |
| Direct fetch expressions | 21 | 21 | None | None | None |

Original named functions (all retained): `escapeHtml`, `safeImageUrl`, `$`, `token`, `authHeaders`, `ageOf`, `isDeceased`, `ageClass`, `updatePersonActionAvailability`, `nameOf`, `shortNames`, `dateUS`, `dateInputValue`, `nullable`, `setPageStatus`, `compactFamilyRow`, `wirePersonLinks`, `loadContactEventCounts`, `loadPerson`, `loadRelationships`, `showImageContextMenu`, `hideImageContextMenu`, `openPictureZoom`, `closePictureZoom`, `loadImages`, `fillEditForm`, `saveEdit`, `clearPictureForm`, `saveNewPicture`, `deletePictureCard`, `openDeletePictureModal`, `deleteSelectedPictures`, `makeProfilePicture`, `relatedPersonData`, `clearRelatedForm`, `oneTreeRedirect`, `renderRelatedDuplicates`, `checkRelatedDuplicates`, `askPartnerParent`, `chooseSharedParentPeople`, `askWhichParentsApplyToSibling`, `askWhichSiblingsShareParent`, `eligibleChildrenForPartner`, `askWhichChildrenSharePartner`, `runPostRelationshipQuestions`, `useExistingRelationship`, `saveRelatedPerson`, `navigateTo`, `deletePerson`, `setNetworkButtonStatus`, `loadNetworkButtonStatus`, `setNetworkVerification`, `loadNetwork`, `networkValue`, `saveNetwork`, `deleteNetwork`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/js/FTPerson.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
