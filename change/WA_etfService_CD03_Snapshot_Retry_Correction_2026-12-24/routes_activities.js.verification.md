# routes/activities.js — original-to-final verification

Authority: exact current WonderfulAppsRender Drive file (read only). Owner-approved focused CD-03 Step A, 2026-12-24. Prior December 23 correction retained. Core CS-06/CS-12, Detailed DATA-001 and delivery v1.2 §B.1 apply; no D01–D14 policy changes.

- Original SHA-256: `d518f9a3083c9094dece90562a7575b7c49234c97fba84afacd1869a27fc5f7d`
- Final SHA-256: `b16bd969fdb238229fb7b6de972fdc2da0cf6663803d4145c50383b91e5691fa`
- Entire comparison: attached complete unified diff; exact forward and reverse reconstruction PASS, including line endings.
- All changed lines classified as authorized direct implementation or necessary support/documentation. Unexplained differences: zero.

**Hunks:** original and final line 8 imports new helper; line 122 switches POST / create only. Existing update and delete continue to use original withTransaction. The existing auth and validation middleware, duplicate name check, user-scoped SQL, sequence allocation on same connection, result/HTTP status and error handling are unchanged. No route, SQL string, external call, UI or permission changed.
**Tests:** actual create handler invoked with staged partial write and injected snapshot conflict, success after rollback, exact SQL/argument and response equivalence to normal original success, retry exhaustion, uncertain commit, existing duplicate 400 with no ID allocation, and route inventory. Middleware registration is compared, not a live authentication or validation-server test. Live concurrent independent activities and weight-linked activities remain Step D.

Rollback: exact pre-install copy, as described in install/INSTALL.md. No automated authoritative file writes.
