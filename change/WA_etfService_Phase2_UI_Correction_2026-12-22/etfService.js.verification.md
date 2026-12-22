# httpdocs/js/etfService.js — change verification

December 22, 2026; approved by owner for Step B. Active authority: Google Drive WonderfulAppsRender (exact fresh source).

- Original SHA-256: `4b7b4b6826d9f3d44c270962dcded65f71db44394fb368adb9773691230db8ed`
- Final SHA-256: `8608d73e31f9f97490c9b2ccbe23e877bb9b8cd818dab23f810260ac69c7216f`

## Every changed hunk (original → final)
| Hunk | Examination and justification |
|---|---|
| 4–9 → 4–12 | Bind existing message and new result dialog/title and local focus target. No credentials stored. |
| 29–34 → 32–44 | Existing reset still clears session/generation/input/cards/readiness/message; additionally resets result title/focus and closes instruction/result dialogs on pagehide/session transition so previous user results do not persist. |
| 48–53 → 58–72 | Relocate setup control from actions to first element of provider body, using same existing dialog and click behavior, renamed Setup Account Instructions, scoped class, accessible dialog indicator; focus only connected button on close. Preserve supported-provider restriction. |
| 76–86 → 95–100 | Remove old duplicate setup control, leaving Verify & Save/Replace, Compare API Key, Test Connection and Remove Key block unchanged. |
| 97–103 → 111–117 | Remove redundant Data provider paragraph alone; preserve all actions and section insertion. |
| 138–144 → 152–159 | Move temporary Working message to existing session status; collect final outcome locally rather than writing off-screen. Same pending, input clearing and disable logic. |
| 152–181 → 167–210 | All original success, compare match/mismatch, remove, server errors and uncertain outcome messages are retained, now stored locally. Same mutation and no retry. Status refreshed as before; after refresh and same-session check open provider-named result dialog. On status failure keep result and add reload guidance; suppress stale session failures. On Close clear message and return focus to refreshed masked field (ETF Menu fallback when cards unavailable); ignore queued close if dialog reopened. Existing menu and lifecycle registration unchanged. |
No unexplained formatting or other modifications.

## Structural and impact examination
All original 9 named functions retained (node, clearInputs, reset, sameSession, button, showProvider, refresh, restore, perform); no new request endpoint, storage, dependency or provider data. Added only popup bindings, focus state and close handler; existing setup click handler relocated. Exact unchanged source section assertions for session guard, button factory, input/validation, all credential buttons/confirmation, refresh/restore, fetch mutation body/headers/no-store, menu and page lifecycle. Original vs candidate fixture request trace identical for five actions, including status refresh. Results are inserted with textContent, never innerHTML. Existing backend controlled public error contract and encrypted-token architecture untouched. Same-session checked after response and after refresh; reset closes stale popups. Focus target deliberately set to masked entry field after refresh because previous controls are detached; fallback ETF Menu if unavailable. Working indication uses top session status while original disable behavior retained. No changes to provider request limits, cache, encryption, database, entitlement or other pages.

## Verification and outstanding acceptance
Complete unified diff and forward/reverse patch exact reconstruction PASS. Zero unexplained differences. See test_evidence.md for executed isolated tests and limitations. Owner local visual checks and acceptance are outstanding. No Git/Drive/Render/DB write performed.
