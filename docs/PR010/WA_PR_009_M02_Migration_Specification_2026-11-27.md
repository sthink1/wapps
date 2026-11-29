# WA-PR-009 / IR-13 — M02 controlling migration specification
November 27, 2026 | Includes WA-PR-010 D05-B | Step A specification for owner review

## Authority and scope
Final accepted staging schema is authoritative; production supplies genuine operational records and account identities. Staging entitlements are authoritative by username. No staging-only users or test records. Preserve all 17 production IDs and password hashes; charter remains ID 61 and receives approved Platinum ADMIN_GRANT through 2200-01-01. Exclude glaw and staging ID 64. Charter password change is separate. Owner confirmed no activity since dumps; reconfirm immediately before real cutover. No implementation, database writes, deployment, or merge authorized by this document.

Sources: root README (Nov 19 transition decision), standard/WA_File_Development_and_Delivery_Process.md, Nov 22 R20 reconciliation, Nov 18 subscription matrix (historical; superseded by Nov 27 snapshot and owner decisions), Nov 26 WA-PR-010 acceptance plan. Candidate source at 927bb33; production baseline d92ef54 to be reverified at build.

- Production dump SHA-256: `0baba6ca68a2ea941fb590c9a7f4a2c8e998d0eabfcf574e71afd695c531fcff`
- Staging dump SHA-256: `fc852ac30c7289b2b9dff803b0d90d36277bfd44124694b03e6410b0b82f4154`
- Inventory: 66 production, 74 staging, 65 common, 75 distinct.

## Final Family Tree examination
Candidate routes/familyTree.js (blob 440a323df0861f43026d1cce7b7037de1c018508), lines 5292–5350: latest completed VERIFIED response controls email state; approval requires unanswered, unexpired matching email. routes/ftPrivacy.js (blob 18206bd3bbdc1d885e2352d21623c2ef2d475229), lines 51–59, 119–144, 209–231: page unlock requires matching person/user/session hash and unexpired time; request approval requires current primary verified email and unexpired unanswered request. routes/notifications.js: network approval requires unexpired unanswered link and matching contact. JWT rotation does not invalidate these independent capabilities.
Production snapshot response counts: contact email 12 VERIFIED / 1 SUPERSEDED; network 16 APPROVED / 5 SUPERSEDED / 1 SUPPRESSED / 1 DECLINED; privacy 18 APPROVED / 5 SUPERSEDED / 2 DECLINED. No NULL responses in these snapshots; FTPrivacyUnlockT has no INSERT records. Preserve completed responses and current privacy state. Proposed defensive expiry for future unanswered records uses strictly past ExpiresAt, not fabricated user decisions. Test expiration boundaries and unchanged privacy/participation. Existing keys and proposed keys are sensitive; do not expose them. No One Tree corrections authorized.

## All-table migration matrix
Every source/target table appears once. Default copy means explicit columns from production, preserve identities, relationships, timestamps and records; verify counts and canonical row equality. Always create schema from final staging definitions; never copy staging data indiscriminately.

| Table | Production | Target | Treatment |
|---|---|---|---|
| `ActivitiesT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `AdminSubscriptionGrantT` | Yes | No | Retired: retain original 12 rows in restricted original backup/archive; approved staging entitlements control; do not create table in target. |
| `AdminTransferAuditT` | No | Yes | Initialize empty; no staging audit records. |
| `AdminTransferStateT` | No | Yes | Initialize ControlID=1; all other columns NULL; no pending transfer. |
| `AppT` | Yes | Yes | Copy production configuration; snapshot matches staging; recheck. |
| `BudgetCardT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetDescriptionT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetEstimateAllowanceT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetInT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetLeaseRentT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetLoanT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetMyInvestmentT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetMyMoneyT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetOutT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetRecurrenceMonthlyDayT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetRecurrenceT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetRecurrenceWeeklyDayT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `BudgetSubscriptionT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `ConsentTextVersionsT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `etfActivityT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `etfCategoryT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `etfSymbolT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FamilyTreeT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTContactEmailVerificationT` | Yes | Yes | Preserve completed production records including latest VERIFIED state; expire unanswered rows without altering completed responses; reissue explicitly if needed. |
| `FTContactT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTEventPersonT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTEventT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTFamilyTreeActivityT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTFamilyTreePersonT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTFamilyTreeUserT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTImageT` | Yes | Yes | Preserve genuine metadata and object references; verify R2 consistency without writing objects. |
| `FTNetworkT` | Yes | Yes | Preserve genuine participation, verified addresses/status and consent; do not infer from expired requests. |
| `FTNetworkVerificationT` | Yes | Yes | Preserve completed production records; expire unanswered rows strictly before cutover time; preserve established FTNetworkT state. |
| `FTNotificationT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTParentT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTPartnerT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTPersonMergeT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTPersonPrivacyT` | Yes | Yes | Preserve exact production privacy flags and key values; never expose keys in evidence. |
| `FTPersonT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTPetT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTPrivacyAttemptT` | Yes | Yes | Preserve production attempt history including rate-limit timestamps. |
| `FTPrivacyRequestT` | Yes | Yes | Preserve production history; expire unanswered requests strictly before cutover time; do not approve/decline on migration or change privacy settings. |
| `FTPrivacyUnlockT` | Yes | Yes | Initialize empty; no page capability carried forward. |
| `FTRecordArchiveT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTSiblingT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `FTTreeMergeT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `InterestEarnedT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `LoginIpRateT` | No | Yes | Initialize empty; enforce accepted rate limit and monitor cutover. |
| `LoginRateT` | No | Yes | Initialize empty; enforce accepted rate limit and monitor cutover. |
| `LoginVerificationT` | Yes | Yes | Initialize empty; invalidate old challenges; retain original backup securely, no live codes in evidence. |
| `NotificationConsentHistoryT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `NotificationHistoryT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `NotificationPreferencesT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `NotificationSuppressionT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `PasswordResetRateT` | No | Yes | Initialize empty; enforce accepted rate limit. |
| `PasswordResetT` | No | Yes | Initialize empty; reject old reset links. |
| `PromoCodeT` | Yes | Yes | Preserve production codes, usage counters and configuration; validate references to approved entitlements. |
| `PromoRedemptionT` | Yes | Yes | Preserve genuine redemption history, including former promotional subscriptions. |
| `SubscriptionPlanT` | Yes | Yes | Copy production reference rows; snapshot matches staging; recheck plan IDs/names. |
| `SystemSettingsT` | Yes | Yes | Copy production settings; snapshot matches staging; recheck. |
| `TNNADeviceT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `TNNARefreshTokenT` | Yes | Yes | Preserve production history; revoke all unrevoked rows at cutover, preserve existing revocation times; test old refresh rejection in both candidate and rollback. |
| `TNNAUserT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `TNNAVersionT` | Yes | Yes | Preserve production configuration, compare with accepted staging release policy before cutover. |
| `TrackUsageT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `UserAgreementHistoryT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `UserSecurityT` | No | Yes | Initialize one per production account, SecurityVersion=1, UpdatedAt=cutover UTC. |
| `UserSequenceT` | Yes | Yes | Preserve counters and verify next value cannot collide with migrated identifiers. |
| `UsersT` | Yes | Yes | Preserve production IDs, attributes and password hashes; IsAdministrator=1 only for ID 1 after username match; all others 0. |
| `UserSubscriptionT` | Yes | Yes | Import production rows then reconcile to approved staging entitlements by username; preserve existing row IDs/creation history; insert missing rows with new IDs; see subscription matrix. |
| `UserUsageT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `WebRefreshTokenT` | No | Yes | Initialize empty; reject prior refresh tokens. |
| `WebSessionT` | No | Yes | Initialize empty; require fresh authentication. |
| `WeightActivitiesT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |
| `WeightsT` | Yes | Yes | Copy genuine production rows unchanged; validate references and ownership. |

## Subscription matrix
All target rows Active=1. Preserve production subscription IDs when present. Match plan IDs and validate PromoCodeID against genuine production reference data. Use staging StartDate for entitlement specification; for charter this changes 2026-10-11 to 2026-11-02 (owner approved November 27, 2026); preserve original creation timestamp and archived original row. Do not copy staging subscription row IDs or timestamps. Record migration ModifiedDate for changed rows. Existing unchanged rows remain unchanged.

| Production ID | Username | Staging ID | PlanID / plan | AccessType | StartDate | EndDate | PromoCodeID | Operation |
|---:|---|---:|---|---|---|---|---|---|
| 1 | sthink | 1 | 4 / Diamond | ADMIN_GRANT | 2026-09-15 | 2200-01-01 | NULL | Update |
| 40 | eg | 40 | 4 / Diamond | ADMIN_GRANT | 2026-09-15 | 2030-12-31 | NULL | Preserve |
| 42 | egalvin | 42 | 3 / Platinum | PROMO | 2026-09-15 | 2026-12-31 | 1 | Preserve |
| 43 | malcolm4 | 43 | 3 / Platinum | ADMIN_GRANT | 2026-11-19 | 2200-01-01 | NULL | Insert |
| 44 | laurel | 44 | 3 / Platinum | ADMIN_GRANT | 2026-09-20 | 2200-01-01 | NULL | Update |
| 45 | sthink6386 | 45 | 3 / Platinum | DEVELOPMENT_TRIAL | 2026-09-19 | 2026-10-19 | NULL | Preserve |
| 48 | mpgoutlook | 48 | 3 / Platinum | DEVELOPMENT_TRIAL | 2026-09-16 | 2026-10-16 | NULL | Preserve |
| 49 | cotravel | 49 | 3 / Platinum | ADMIN_GRANT | 2026-09-21 | 2200-01-01 | NULL | Update |
| 51 | mmintonec | 51 | 3 / Platinum | ADMIN_GRANT | 2026-09-22 | 2200-01-01 | NULL | Update |
| 52 | janet | 52 | 3 / Platinum | ADMIN_GRANT | 2026-11-19 | 2200-01-01 | NULL | Insert |
| 53 | jlm4212 | 53 | 3 / Platinum | ADMIN_GRANT | 2026-09-26 | 2200-01-01 | NULL | Update |
| 54 | b0ulderagalvin | 54 | 3 / Platinum | ADMIN_GRANT | 2026-09-29 | 2200-01-01 | NULL | Update |
| 55 | dswim | 55 | 3 / Platinum | DEVELOPMENT_TRIAL | 2026-09-29 | 2026-10-29 | NULL | Preserve |
| 56 | mpgiii | 56 | 3 / Platinum | ADMIN_GRANT | 2026-10-02 | 2200-01-01 | NULL | Update |
| 57 | mgalvinnj | 57 | 3 / Platinum | ADMIN_GRANT | 2026-10-04 | 2200-01-01 | NULL | Update |
| 58 | kelsey | 58 | 3 / Platinum | ADMIN_GRANT | 2026-10-10 | 2200-01-01 | NULL | Update |
| 61 | charter | 64 | 3 / Platinum | ADMIN_GRANT | 2026-11-02 | 2200-01-01 | NULL | Update |

Totals: 17 subscriptions, 10 updates, 2 inserts, 5 unchanged; 2 Diamond grants, 11 Platinum grants, 1 Platinum promo, 3 Platinum development trials. dswim intentionally follows staging trial rather than legacy production grant. Historical grant and promotional redemption data remain preserved securely.

## Authentication and configuration
Approved: preserve production password hashes; fresh browser and TNNA login; invalidate old codes/reset/session/refresh credentials. Candidate verifier requires client, securityVersion, browser session and valid HS256 signature; TNNA refresh endpoint independently accepts unrevoked unexpired refresh rows. Generate distinct fresh candidate and rollback JWT secrets outside package. Rollback must ALSO revoke old TNNA refresh credentials, invalidate legacy challenges, verify old authentication routes and prevent revived temporary privacy capabilities; rotating secret alone is insufficient. Preserve original backup unmodified; operate on a controlled recovery copy if necessary. ADMIN_USERNAME=sthink plus DB flag for ID 1. No admin transfer in production without separate approval. Verify SystemSettingsT, SubscriptionPlanT and AppT (previously equal) and all production-specific environment settings. No real secrets in package.

## Step B–D rehearsal acceptance gates
M03–M05: separate synthetic production-shaped and candidate DBs; preserve D05-A; exact schema from dumps, synthetic IDs and relationships, test each mapping and edge case; local identity guard preserved; dedicated restricted runtime; no genuine data or external side effects. M06–M08: verify 74 target tables, explicit column mappings, row counts, canonical data comparisons, FK orphan checks, unique keys, ownership, sequence/auto-increment floors, privacy, 17-account entitlement model and sole admin; reject staging-only IDs; check grant archive. M09: browser and TNNA fresh auth, old token rejection, reset/verification rejection, privacy authorization and session revocation. M10–M12: production v9 to candidate v12 to production v9, normal browser updates without clearing caches, multiple tabs, unsaved synthetic form, unrelated-cache effects, no unintended mutation; explicitly document older worker cache deletion behavior and HSTS persistence. M13: prove rollback before writes and after representative synthetic inserts/updates/deletes; capture and reconcile post-cutover data with IDs and relationships, fail closed on non-representable changes; no silent loss; if safe recovery unavailable, stop and do not resume production writes. M14–M15: verified backups/restoration, write suspension, cutover plan, independent review, owner acceptance; separate merge/deploy/database approvals.

## Open review gates and limitations
This specification covers all table names and the remaining examined Family Tree endpoints; it is not executable SQL or proof of migration. Charter StartDate handling is owner approved. Proposed defensive expiration and the complete specification remain subject to owner review before build. Full reference data reconciliation (including PromoCodeT, TNNAVersionT), source/target data integrity, precise legacy rollback credential consumers, actual production ingress and external resource checks remain Step B/D gates. Do not import real dumps into internet-connected rehearsal; approved isolation covers synthetic data only. Preserve deferred One Tree findings, CDN integrity limitations, SVG single-record defect, accidental backup files and accepted D05-A/N01–N08 results. Reconcile cumulative effort against 40-hour ceiling before build; stop on critical blocker. No tests executed against database or application in this examination.

## Production maintenance window — owner planning direction, November 27, 2026
Plan up to one day of production unavailability, with advance and completion notifications. Suspend public browser and TNNA access and all production writes before the final consistent backup; verify background jobs and other writers are quiescent. Migrate into a separate database, validate under restricted access, and obtain explicit owner approval before reopening. Maintain a verified rollback pairing and preserve post-reopening transaction recovery requirements. Exact date, maintenance mechanism, notification wording, merge, deployment and production database actions require separate authorization.
