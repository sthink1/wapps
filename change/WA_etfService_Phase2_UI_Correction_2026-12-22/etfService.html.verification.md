# httpdocs/etfService.html — change verification

December 22, 2026; approved by owner for Step B. Active authority: Google Drive WonderfulAppsRender (exact fresh source).

- Original SHA-256: `4dd2fa23d2f03b67e7bde96e97159a596acde42bc63b299ceb0d9805eaf27769`
- Final SHA-256: `ccb9ffe24c9dd58f889c6a8ff0b0e6ebb39e2f3dd01a363ed18d9835db046962`

## Every changed hunk (original → final)
| Hunk | Examination and justification |
|---|---|
| 140–148 → 140–161 | Remove .note, whose sole consumer was approved redundant attribution footer; add scope-limited compact black/white inline-block auto-width button, narrow padding, border similar to propertyInfo Paste Instructions with existing shared raised shadow; add result message wrapping/line height. All other CSS selectors, values, order and responsive rule unchanged. |
| 193–211 → 206–223 | Move serviceMessage out of main to result dialog (see last hunk); replace Tiingo setup heading/list with owner-provided URL, Start Free Account, setup/terms/email, documentation, exact step 5 1.1.2 Authentication, copy Your API Token, return/paste/save or replace; preserve existing-account path, private password reminder, separate tab/referrer protections and close form. |
| 213–224 → 225–237 | Replace Finnhub heading/list with URL, Register, free account, copy API key and return instructions, same privacy/link/close behavior. |
| 226–242 → 239–264 | Replace Massive heading/list with URL, Create Account, free Stocks Basic, exact step 4 Keys section, copy Key and return instructions; preserve close form and separate link. Add result dialog with named/described title and original serviceMessage identity, live status and autofocus Close. Footer and script references untouched. |
No unrelated formatting differences.

## Structural and impact examination
HTML parser passed balanced elements, unique IDs, original ID attributes, unchanged page header, explanatory text, readiness, provider container, footer and script references. Three setup dialogs retain existing IDs/forms, new result dialog unique IDs and accessible name/description. Link targets explicitly separate and no opener/referrer. The shared `css/wa-buttons.css` was read from active Drive and matches prior baseline SHA-256 46a4466fa4959fd6441735ebbe96a9549960ee7737dde59d90c8060cf570c311. The existing shared class remains applied; it adds shadow/transform but does not set width or colors. Existing green buttons retain original CSS. propertyInfo.html used only as reference SHA-256 d7b7b9470d213150f89fcef7b1077bb6e0063afc5da56a88d572a4a88a9d2cfa; not modified. Native dialog uses existing responsive width, max-height, backdrop and close form. Browser rendering is outstanding, not a claimed visual pass. No provider behavior, permissions, data, or navigation changes; provider-specific attribution in price pages not changed.

## Verification and outstanding acceptance
Complete unified diff and forward/reverse patch exact reconstruction PASS. Zero unexplained differences. See test_evidence.md for executed isolated tests and limitations. Owner local visual checks and acceptance are outstanding. No Git/Drive/Render/DB write performed.
