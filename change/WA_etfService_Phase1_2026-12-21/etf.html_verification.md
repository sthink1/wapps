# httpdocs/etf.html — Standard #1 verification

Authority: active Drive WonderfulAppsRender, file ID 1NUjuqQ0Rk_F6O3WW28Mk6sQsmGqibqgw, owner-confirmed synchronized from etfService at 904fc714f6cdb87f566bd3be5e8324656d98175f. Exact original recovered from the GitHub blob with CRLF and final newline; its SHA-256 matches Drive metadata 99a296f4abfd5c469517edba6be45cf545718d41682308d0d8eb51ca6c14b0b7. Final SHA-256 in SHA256SUMS.txt.

## Five-level verification

1. Complete comparison: etf.html.diff has exactly two hunks. Hunk 1 adds a line break after the existing ETF Test button and adds ETF Services. Hunk 2 adds only goETFServices(), which navigates to etfService.html. Both are directly authorized Phase 1 navigation. Reversing the exact additions reconstructed the original bytes; forward replacement produces the packaged bytes. Existing CRLF retained. No unrelated formatting edits; legacy indentation retained to avoid a separate unapproved whole-page cleanup.
2. Structural: all existing controls, IDs, script references, handlers, description text, classes, CSS rules, responsive styles, footer and existing navigation remain byte-identical except the specified line break. All existing seven navigation actions and their destination strings remain present. One new button/handler. No changes to data calls, initialization, auth or tracking.
3. Functional impact: existing ETF menu action area grows by the intended row; no style rules or existing navigation are changed. New page is network-only under the existing service-worker allowlist. The cached ETF menu is network-first, revalidated on normal online navigation. Old cached menu may not show the new button while offline, which is acceptable for this online-only trial.
4. Independent testing: reverse reconstruction and source structural checks passed; actual new controller tested with simulated DOM. Existing accepted WA tests preserved by owner direction. Chromium launch failed in the workspace; real browser navigation, exact visual rendering and mobile modal behavior are pending Step D and have not been marked PASS.
5. Exact final deliverable: see SHA256SUMS.txt, package verification and test evidence. Zero unexplained source differences.

Applicable: CS-01/02/07/08/09/10/11/12; WA-PRESERVE-001, WA-FORMAT-001, WA-FRONT-001, WA-SHARED-001, WA-CACHE-001, WA-REVIEW-001. No new DB/schema, entitlement, auth or native changes in this file. D07 browser compatibility remains subject to bounded Step D checks. No existing Stage 6 assertion reopened. Scope approved; owner installation and acceptance remain pending.
