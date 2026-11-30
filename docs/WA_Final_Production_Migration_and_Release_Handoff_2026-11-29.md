# Wonderful Apps — Final production migration and release handoff

**Date:** November 29, 2026  
**Status:** Non-deploying merge complete; production planning only.  
**Destination:** `docs/WA_Final_Production_Migration_and_Release_Handoff_2026-11-29.md` (new).

## 1. Start here — P01, agree detailed scope

First read the authoritative root README.md in Google Drive My Drive/wonderfulApp (folder ID `1SBkEcRIb-ekv83-EoZXHkH0cderSHWec`, Windows mirror `G:\My Drive\wonderfulApp`). Consult approved Core v1.0, Detailed v0.4.1, decision register D01–D14 and subsequent decisions, and `standard/WA_File_Development_and_Delivery_Process.md` v1.1. Then read `docs/WA_Non_Deploying_Merge_Final_Acceptance_2026-11-29.md`, final independent reviews and M5 response, plus existing PR009 acceptance and migration specifications.

**First genuinely outstanding action:** inspect authoritative latest production and revised test `*dump.sql` metadata/schema, identify which dump represents each environment, ask owner whether each is current, and establish the exact approved production schema/migration baseline under Step A. Do not request database queries until dumps have been examined and missing/stale/live-only facts identified. No creation, imports, live changes or scripts executed at P01. Review any existing production runbook before proposing a new one. Proceed one step at a time, combining relevant checks and preserving accepted evidence.

## 2. Current checkpoint and approved direction

- Main `2bc3def9d4ab9459dfe9cce26accce3f273279aa`, tree `4aca6a44a3a6c1ca2f9a5c751c465e698ec225ea`; reviseLogIn `416b59914fc6ab6b86521e9a714c8c917ca227cb` same tree. M1–M6 complete; no further merge required.
- Render production wapps at wonderfulappscompany.com still Live `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e`, Auto-Deploy Off; existing production DB unchanged. Render staging wapps-stage6-test last confirmed Live 416b599. Owner declined direct Render integration; use owner-supplied non-secret evidence.
- Approved new database name **`wapps_production_v2`**, hosted on HelioHost Morty2. Create new database from tested revised schema, migrate genuine production data, preserve original production database. Dedicated user/credentials recommended; exact identity and permissions need approval. No new database yet created under this plan.
- Owner plans Render Starter upgrade at production cutover with new DB, to avoid inactivity spin-down. Morty2 advertised uptime does not guarantee database connectivity. No billing or service change authorized yet.
- Keep WonderfulAppsRender primary development, WonderfulAppsProduction main integration, and existing WA-Helio-Production worktree. Keep reviseLogIn while staging relies on it; deletion separately approved after successful production acceptance/stability. Future refactor/oneTreeM development deferred; do not reopen now.

## 3. Proposed release milestones (not execution authorizations)

| ID | Action / acceptance gate |
|---|---|
| P01 | Agree detailed migration and cutover plan, schema provenance, source/target identities, data handling, scope, tests, recovery and stop criteria. |
| P02 | Owner-authorized creation of wapps_production_v2 and dedicated least-privilege user, verify identity and isolation. |
| P03 | Install exact approved revised schema, validate tables, constraints and expected reference/security records. |
| P04 | Fresh genuine-data migration and recovery validation in offline isolated restored copy; approve exact executable migration package and reconcile results. No synthetic runner against genuine/live DB. |
| P05 | Disposition remaining production-specific gates and residual risks; prepare only necessary corrections/tests. |
| P06 | Owner-reviewed executable cutover/rollback runbook, exact deployable rollback, maintenance/write freeze, backups, private environment settings, Starter upgrade sequencing. |
| P07 | Explicit authorization for actual production cutover, with prerequisites and recovery decision gates met. |
| P08 | Owner-controlled final consistent backup, migration, validation, coordinated configuration and deploy, restricted acceptance before reopening. |
| P09 | Verify actual live SHA, production database identity, focused acceptance and first 72h monitoring; later cleanup separately approved. |

P02–P06 sequencing may be refined at P01 to ensure isolation and recovery. Do not treat this table as authorization to run anything. Fresh genuine-data dump handling must avoid upload of raw sensitive records into chat or Git; minimize exposure and keep secrets private.

## 4. Migration and rollback requirements

Use authoritative dumps and approved PR009 migration mapping as baseline. Historical Nov 27 dump/rehearsal: source 66 tables, revised target 74 tables; validate current exact inventories rather than assuming unchanged. Preserve accepted PR009 M03–M14 and M15 documentation. PR009 tested synthetic migration/recovery; not genuine production data conversion. Recovery covered nine named business tables only; confirm exact supported tables from the existing specification. Preserve stopped PR009 and rollback PWA directories; do not rerun synthetic rehearsal or overwrite its evidence.

Plan exact schema and table/column mapping, genuine user/business data and security/reference records, entitlement consistency, uniqueness/FKs, logical and sequence integrity, R2 object references, admin identity, credential invalidation and sensitive-data handling. Establish source write freeze, consistent backup, restore proof, reconciliation and acceptance thresholds before cutover. Do not simply copy synthetic target DB contents. Use the existing test schema as approved structural reference, not synthetic account data. Separate owner authorization for live DB operations and cutover.

Rollback must pair compatible old application and recovery schema, with old baseline d92ef54 plus corrected v9 worker (SHA-256 `5479f5febfc3a4965b9ef75083564085788761f25bea2701731c30efff6c1cbb`), unique cache generation, HTTPS and separate JWT secret. Original reverse PWA failure remains recorded; corrected v13 worker passed six targeted assertions, not complete deployable rollback certification. Prepare exact deployable rollback artifact, validate genuine-data recovery offline, distinguish pre-write rollback from post-write forward repair/reconciliation. Never discard accepted writes or stale/missing R2 references. FR-01 admission restriction is not required by owner-approved policy; preserve existing privacy, entitlement and suspension protections in any rollback. Do not assume old code enforces every revised protection; investigate concrete differences before permitting access. Restrict public traffic/writes during acceptance by an effective control, not mere notification delay.

## 5. Remaining production release gates

Use prior evidence first; do not repeat full R01–R20, PR009, browser suite or R18 lifecycle/device tests. Preserve the deferred One Tree security findings and suspension. FR-01 closed with owner approval (subscription eligibility permits access to any Tree, no membership authorization). No new admission system. Privacy/entitlement/suspension rules remain mandatory.

- FR-02/FR-03 account lockout/registration abuse: preserve dispositions and monitoring; record release decision.
- D09 consumed-refresh replay: separate containment exception/fix decision.
- D10 native access JWT up to eight hours after logout: explicit release invalidation decision; verify actual native revoked-refresh/re-login only if compatible final-app evidence missing. Separate Motorola device acceptance already established.
- Administrator transfer remains operationally prohibited until separately authorized rehearsal; policy is not technical disablement. Preserve approved full administrative privileges.
- Production IP trust/login IP throttle: keep disabled pending proven ingress provenance and owner decision; retain account/challenge/reset/global protections.
- Safari: focused actual coverage or explicit support restriction. Final hosted smoke on exact production release: HTTPS/HSTS, cache headers, auth/Origin/no-store, ordinary/admin login, mail, protected read, database identity/UTC/TLS/pool, native origin compatibility. Avoid unnecessary data writes; separately approve necessary write tests.
- Final database identity must meet current stage6Environment.js constraints (approved host/port, new name/user not blocklisted, TLS required, pool 1–5, production mode, canonical HTTPS origin and matching allowed/public origins). Review actual source before configuration. Set release gate last as part of authorized cutover; secrets never shown in chat or committed. Verify mail/R2 and TNNA/custom domain compatibility.
- Rollback readiness and genuine-data migration/recovery as above. Hard stop for material authorization, data integrity, credential or availability failures; monitor first 72 hours. Do not label merge acceptance as production certification.

## 6. Operating discipline and records

Strict read-only assistant access to local project, Google Drive, GitHub, Render, DBs and production. Owner alone installs, commits, configures and executes authorized operations. A→B→C→D: agree scope/criteria, approved build/test package, manual installation and Drive sync, controlled acceptance then authorized commit; merge/deploy/DB separate. One coherent ZIP with exact paths, full revised source, per-revised-file unified diff and separate verification MD, SHA-256/test evidence, install/ instructions and rollback, no .original copies. Preserve accepted results and avoid unnecessary packages/tests. Retain 40-hour planning ceiling and critical-blocker reassessment; do not recalculate cumulative time without evidence.

Key prior records: `review/WA_Codex_Final_Independent_Production_Readiness_Review_2026-11-29.md`, `review/WA_Claude_Final_Independent_Production_Readiness_Review_2026-11-28.md`, `review/WA_Final_Independent_Review_Comparison_and_Merge_Path_2026-11-29.md`, `review/WA_Codex_M5_Focused_Independent_Merge_Confirmation_2026-11-29.md`, `docs/WA_Post_Final_Review_Merge_Handoff_2026-11-29.md`, `docs/WA_PR009_M15_Consolidated_Acceptance_2026-11-28.md`, `docs/WA_Release_Gates_After_PR009_2026-11-28.md`, `docs/WA_PR009_Rollback_PWA_Acceptance_and_Continuation_2026-11-28.md`. Earlier handoff contains historical FR-01 proposal superseded by owner closure; retain other accepted evidence and gates.

## 7. Evidence boundary

Prepared from completed conversation, prior handoff and M5 evidence. No new live database, Render, GitHub or runtime verification performed for this handoff. Current dump freshness, exact production environment identity, actual privileges, migration SQL and cutover/rollback execution details remain to be established. Do not request redundant merge proof. No production change authorized by this handoff.
