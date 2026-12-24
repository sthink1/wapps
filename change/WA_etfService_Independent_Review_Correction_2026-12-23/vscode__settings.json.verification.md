# .vscode/settings.json — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec`
Candidate SHA-256: `f83ff7a9db60e78d8f2a2018978c1acb86da3c6352ffbaf46eb29ed5c97ea6ec`

## All changed hunks and authorization
- C06: Drive file already restored to main-equivalent; separate Git candidate diff and hashes attached.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Parsed JSON equal to authoritative Drive and main semantically; Git candidate difference documented.

Documentation or editor settings only; no application runtime changes.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

Git original SHA-256: `57d0ad307bf4a6ce9cdb7431d8660c62cbeb4b0dc434cd4769e74604e8d83fb3`; main original SHA-256: `d35162c47a80b0aa3ae9f1f5d387f1aebdb794f21746fce95ec3e48c9de10d1f`. Drive and main parsed JSON equal; original Drive and delivered bytes identical.
