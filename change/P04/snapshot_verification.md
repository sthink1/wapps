# P04 snapshot model and static verification — November 30, 2026

Status: MODEL / STATIC PASS; MariaDB execution NOT RUN. No production authorization.

Sources (SHA-256):
- `wappsHelioProductionDump.sql`: `60877491a1fbf6d248553b4d5386647d9bdc296f72adb77c138b5f9c39f7051f`
- `wappsHelioProductionV2SchemaDump.sql`: `d43b8a470c68a7293aa65a7cf761be14ba81a3b4f6b92f05304e310f1a15446a`
- `wappsHelioTestDump.sql`: `38b26c87f2b22ec815afc3f32a7cbb5f4b63c08c89cf43e1de5d2f2afcb6b48b`
- PR009 M02 controlling specification (Nov 27) and M15 acceptance (Nov 28).

Parsed all phpMyAdmin INSERT tuples into an in-memory Python model. Verified explicit column order, 66 source / 74 target tables, 63 shared copy mappings, 17 account identity matches, 17 subscription matrix matches (5 preserve/10 update/2 insert), new security/admin initialization, exact retained data in all unaffected tables, source credential revocation and historical UserID46 membership exception. Expected snapshot candidate 22,672 rows; pre-write recovery 22,664 rows; source 23,211 rows. Full row-count matrix below. PK/unique exact-value checks: 122 source, 134 candidate, 122 recovery; declared FK relationship checks: 63 source, 62 candidate, 63 recovery; all passed in model. 15 application sequence families checked; source auto-increment floors checked against max IDs (61 columns); five logical ownership joins checked; no model violations. MariaDB collation/SQL execution, import semantics, actual source restoration, hosted TLS and R2 object existence NOT tested. Source PromoCodeT.Uses differs from staging; preserve source. Other compared reference data AppT, SubscriptionPlanT, SystemSettingsT, TNNAVersionT and ConsentTextVersionsT equal. No raw source row, account name, password hash, token or privacy code in package. SQL includes approved account IDs and aggregate account/entitlement fingerprints as drift checks; keep private. No changes to authoritative files.

Source and target DDL differences in common table column definitions: UsersT adds IsAdministrator; LoginVerificationT adds SecurityVersion and FailedAttempts. Obsolete AdminSubscriptionGrantT stays in source and recovery; nine target-only tables initialized per M02. All SQL writes target isolated aliases only. FK ordering checked topologically; no FK disabling. MariaDB CLI delimiter/compound statement/strict-mode behavior requires real runtime verification.

| Table | Source rows | Candidate expected | Recovery expected | Treatment |
|---|---:|---:|---:|---|
| ActivitiesT | 25 | 25 | 25 | copy unchanged |
| AdminSubscriptionGrantT | 12 | 0 | 12 | retired source only |
| AdminTransferAuditT | 0 | 0 | 0 | empty |
| AdminTransferStateT | 0 | 1 | 0 | initialize |
| AppT | 8 | 8 | 8 | copy unchanged |
| BudgetCardT | 3 | 3 | 3 | copy unchanged |
| BudgetDescriptionT | 25 | 25 | 25 | copy unchanged |
| BudgetEstimateAllowanceT | 10 | 10 | 10 | copy unchanged |
| BudgetInT | 6 | 6 | 6 | copy unchanged |
| BudgetLeaseRentT | 2 | 2 | 2 | copy unchanged |
| BudgetLoanT | 2 | 2 | 2 | copy unchanged |
| BudgetMyInvestmentT | 2 | 2 | 2 | copy unchanged |
| BudgetMyMoneyT | 4 | 4 | 4 | copy unchanged |
| BudgetOutT | 5 | 5 | 5 | copy unchanged |
| BudgetRecurrenceMonthlyDayT | 17 | 17 | 17 | copy unchanged |
| BudgetRecurrenceT | 32 | 32 | 32 | copy unchanged |
| BudgetRecurrenceWeeklyDayT | 10 | 10 | 10 | copy unchanged |
| BudgetSubscriptionT | 7 | 7 | 7 | copy unchanged |
| ConsentTextVersionsT | 6 | 6 | 6 | copy unchanged |
| FTContactEmailVerificationT | 13 | 13 | 13 | copy with approved transformation |
| FTContactT | 10 | 10 | 10 | copy unchanged |
| FTEventPersonT | 122 | 122 | 122 | copy unchanged |
| FTEventT | 122 | 122 | 122 | copy unchanged |
| FTFamilyTreeActivityT | 919 | 919 | 919 | copy unchanged |
| FTFamilyTreePersonT | 158 | 158 | 158 | copy unchanged |
| FTFamilyTreeUserT | 19 | 19 | 19 | copy unchanged |
| FTImageT | 136 | 136 | 136 | copy unchanged |
| FTNetworkT | 5 | 5 | 5 | copy unchanged |
| FTNetworkVerificationT | 23 | 23 | 23 | copy with approved transformation |
| FTNotificationT | 320 | 320 | 320 | copy unchanged |
| FTParentT | 200 | 200 | 200 | copy unchanged |
| FTPartnerT | 51 | 51 | 51 | copy unchanged |
| FTPersonMergeT | 3 | 3 | 3 | copy unchanged |
| FTPersonPrivacyT | 3 | 3 | 3 | copy unchanged |
| FTPersonT | 158 | 158 | 158 | copy unchanged |
| FTPetT | 1 | 1 | 1 | copy unchanged |
| FTPrivacyAttemptT | 21 | 21 | 21 | copy unchanged |
| FTPrivacyRequestT | 25 | 25 | 25 | copy with approved transformation |
| FTPrivacyUnlockT | 0 | 0 | 0 | empty |
| FTRecordArchiveT | 0 | 0 | 0 | copy unchanged |
| FTSiblingT | 7 | 7 | 7 | copy unchanged |
| FTTreeMergeT | 4 | 4 | 4 | copy unchanged |
| FamilyTreeT | 6 | 6 | 6 | copy unchanged |
| InterestEarnedT | 38 | 38 | 38 | copy unchanged |
| LoginIpRateT | 0 | 0 | 0 | empty |
| LoginRateT | 0 | 0 | 0 | empty |
| LoginVerificationT | 547 | 0 | 0 | empty |
| NotificationConsentHistoryT | 39 | 39 | 39 | copy unchanged |
| NotificationHistoryT | 265 | 265 | 265 | copy unchanged |
| NotificationPreferencesT | 17 | 17 | 17 | copy unchanged |
| NotificationSuppressionT | 5 | 5 | 5 | copy unchanged |
| PasswordResetRateT | 0 | 0 | 0 | empty |
| PasswordResetT | 0 | 0 | 0 | empty |
| PromoCodeT | 2 | 2 | 2 | copy unchanged |
| PromoRedemptionT | 4 | 4 | 4 | copy unchanged |
| SubscriptionPlanT | 4 | 4 | 4 | copy unchanged |
| SystemSettingsT | 4 | 4 | 4 | copy unchanged |
| TNNADeviceT | 3 | 3 | 3 | copy unchanged |
| TNNARefreshTokenT | 29 | 29 | 29 | copy with approved transformation |
| TNNAUserT | 3 | 3 | 3 | copy unchanged |
| TNNAVersionT | 1 | 1 | 1 | copy unchanged |
| TrackUsageT | 12829 | 12829 | 12829 | copy unchanged |
| UserAgreementHistoryT | 22 | 22 | 22 | copy unchanged |
| UserSecurityT | 0 | 17 | 0 | initialize |
| UserSequenceT | 39 | 39 | 39 | copy unchanged |
| UserSubscriptionT | 15 | 17 | 15 | copy with approved transformation |
| UserUsageT | 5550 | 5550 | 5550 | copy unchanged |
| UsersT | 17 | 17 | 17 | copy with approved transformation |
| WebRefreshTokenT | 0 | 0 | 0 | empty |
| WebSessionT | 0 | 0 | 0 | empty |
| WeightActivitiesT | 324 | 324 | 324 | copy unchanged |
| WeightsT | 807 | 807 | 807 | copy unchanged |
| etfActivityT | 32 | 32 | 32 | copy unchanged |
| etfCategoryT | 6 | 6 | 6 | copy unchanged |
| etfSymbolT | 107 | 107 | 107 | copy unchanged |
