# P04 hosted migration — manual execution, November 30, 2026
Both SQL files are NEW; install at exact ZIP paths. Supersedes offline execution plan only, retains PR009 and offline evidence. No database change until separately authorized. Never commit genuine exports, passwords, or raw evidence.

1. Before suspension, review package. Confirm all other writers (including TNNA and background jobs) will stop with production; no staging/local connection to V2 until validation. Suspend production only when authorized. Retain old database untouched. Export full production backup with structure, data, auto-increment values; verify file readable and privately stored. Source snapshot is not necessarily November 29.
2. In production phpMyAdmin, execute these read-only source queries after freeze; preserve counts and floor output privately. Compare against prior accepted account/subscription mapping; transformation script enforces fingerprints on imported rows. If source data changed materially (especially account, entitlements, reference or schema), stop and reconcile. Counts may change for normal activity. Source counts:
```sql
SELECT 'ActivitiesT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`ActivitiesT`
UNION ALL
SELECT 'AdminSubscriptionGrantT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`AdminSubscriptionGrantT`
UNION ALL
SELECT 'AppT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`AppT`
UNION ALL
SELECT 'BudgetCardT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetCardT`
UNION ALL
SELECT 'BudgetDescriptionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetDescriptionT`
UNION ALL
SELECT 'BudgetEstimateAllowanceT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetEstimateAllowanceT`
UNION ALL
SELECT 'BudgetInT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetInT`
UNION ALL
SELECT 'BudgetLeaseRentT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetLeaseRentT`
UNION ALL
SELECT 'BudgetLoanT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetLoanT`
UNION ALL
SELECT 'BudgetMyInvestmentT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetMyInvestmentT`
UNION ALL
SELECT 'BudgetMyMoneyT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetMyMoneyT`
UNION ALL
SELECT 'BudgetOutT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetOutT`
UNION ALL
SELECT 'BudgetRecurrenceMonthlyDayT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetRecurrenceMonthlyDayT`
UNION ALL
SELECT 'BudgetRecurrenceT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetRecurrenceT`
UNION ALL
SELECT 'BudgetRecurrenceWeeklyDayT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetRecurrenceWeeklyDayT`
UNION ALL
SELECT 'BudgetSubscriptionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`BudgetSubscriptionT`
UNION ALL
SELECT 'ConsentTextVersionsT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`ConsentTextVersionsT`
UNION ALL
SELECT 'FTContactEmailVerificationT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTContactEmailVerificationT`
UNION ALL
SELECT 'FTContactT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTContactT`
UNION ALL
SELECT 'FTEventPersonT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTEventPersonT`
UNION ALL
SELECT 'FTEventT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTEventT`
UNION ALL
SELECT 'FTFamilyTreeActivityT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTFamilyTreeActivityT`
UNION ALL
SELECT 'FTFamilyTreePersonT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTFamilyTreePersonT`
UNION ALL
SELECT 'FTFamilyTreeUserT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTFamilyTreeUserT`
UNION ALL
SELECT 'FTImageT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTImageT`
UNION ALL
SELECT 'FTNetworkT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTNetworkT`
UNION ALL
SELECT 'FTNetworkVerificationT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTNetworkVerificationT`
UNION ALL
SELECT 'FTNotificationT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTNotificationT`
UNION ALL
SELECT 'FTParentT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTParentT`
UNION ALL
SELECT 'FTPartnerT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPartnerT`
UNION ALL
SELECT 'FTPersonMergeT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPersonMergeT`
UNION ALL
SELECT 'FTPersonPrivacyT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPersonPrivacyT`
UNION ALL
SELECT 'FTPersonT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPersonT`
UNION ALL
SELECT 'FTPetT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPetT`
UNION ALL
SELECT 'FTPrivacyAttemptT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPrivacyAttemptT`
UNION ALL
SELECT 'FTPrivacyRequestT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPrivacyRequestT`
UNION ALL
SELECT 'FTPrivacyUnlockT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTPrivacyUnlockT`
UNION ALL
SELECT 'FTRecordArchiveT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTRecordArchiveT`
UNION ALL
SELECT 'FTSiblingT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTSiblingT`
UNION ALL
SELECT 'FTTreeMergeT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FTTreeMergeT`
UNION ALL
SELECT 'FamilyTreeT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`FamilyTreeT`
UNION ALL
SELECT 'InterestEarnedT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`InterestEarnedT`
UNION ALL
SELECT 'LoginVerificationT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`LoginVerificationT`
UNION ALL
SELECT 'NotificationConsentHistoryT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`NotificationConsentHistoryT`
UNION ALL
SELECT 'NotificationHistoryT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`NotificationHistoryT`
UNION ALL
SELECT 'NotificationPreferencesT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`NotificationPreferencesT`
UNION ALL
SELECT 'NotificationSuppressionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`NotificationSuppressionT`
UNION ALL
SELECT 'PromoCodeT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`PromoCodeT`
UNION ALL
SELECT 'PromoRedemptionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`PromoRedemptionT`
UNION ALL
SELECT 'SubscriptionPlanT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`SubscriptionPlanT`
UNION ALL
SELECT 'SystemSettingsT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`SystemSettingsT`
UNION ALL
SELECT 'TNNADeviceT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`TNNADeviceT`
UNION ALL
SELECT 'TNNARefreshTokenT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`TNNARefreshTokenT`
UNION ALL
SELECT 'TNNAUserT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`TNNAUserT`
UNION ALL
SELECT 'TNNAVersionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`TNNAVersionT`
UNION ALL
SELECT 'TrackUsageT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`TrackUsageT`
UNION ALL
SELECT 'UserAgreementHistoryT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`UserAgreementHistoryT`
UNION ALL
SELECT 'UserSequenceT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`UserSequenceT`
UNION ALL
SELECT 'UserSubscriptionT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`UserSubscriptionT`
UNION ALL
SELECT 'UserUsageT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`UserUsageT`
UNION ALL
SELECT 'UsersT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`UsersT`
UNION ALL
SELECT 'WeightActivitiesT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`WeightActivitiesT`
UNION ALL
SELECT 'WeightsT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`WeightsT`
UNION ALL
SELECT 'etfActivityT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`etfActivityT`
UNION ALL
SELECT 'etfCategoryT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`etfCategoryT`
UNION ALL
SELECT 'etfSymbolT' AS TableName, COUNT(*) AS SourceRows FROM `wapps_production`.`etfSymbolT`;
```
Source auto-increment floors (copy the generated DDL text, not the entire result grid):
```sql
SELECT TABLE_NAME, AUTO_INCREMENT AS SourceFloor, CONCAT('ALTER TABLE `wapps_production_v2`.`', TABLE_NAME, '` AUTO_INCREMENT = ', AUTO_INCREMENT, ';') AS CandidateDDL FROM information_schema.TABLES WHERE TABLE_SCHEMA='wapps_production' AND AUTO_INCREMENT IS NOT NULL AND TABLE_NAME <> 'AdminSubscriptionGrantT' ORDER BY TABLE_NAME;
```
3. Custom SQL export, data only, explicit column names (complete inserts), ordinary INSERT, all tables except AdminSubscriptionGrantT, LoginVerificationT, FTPrivacyUnlockT. No DROP/CREATE/USE/REPLACE/INSERT IGNORE. Enable disable foreign key checks for export/import session and verify export includes SET FOREIGN_KEY_CHECKS=0 before inserts and restores to 1 afterward; check UTC and utf8mb4. Ensure strict SQL mode plus NO_AUTO_VALUE_ON_ZERO in the export header, not just NO_AUTO_VALUE_ON_ZERO. Stop if export settings differ or warnings/errors. Do not import full backup. Check exported INSERT column lists and target table set before use. Import only into verified empty V2 through its dedicated account; no app connected. Import may partially commit; stop on any error, never rerun on partial data. Recreate only candidate tables from accepted schema with separate owner approval if needed.
4. Execute source-generated floor DDL in V2 session after successful import and before transformation. Review all statements target V2 only, no obsolete table. Floors preserve original allocated identifiers, including empty retired-credential tables that still exist. DDL implicitly commits and is not part of transformation transaction. If imported max already implies higher floor retain higher value; verify no decrease below source. No DDL on source. Do not use stale snapshot floors.
5. Import P04_Production_Data_Transformations.sql using V2 account; MariaDB anonymous compound statement uses DELIMITER. phpMyAdmin support is not independently verified. If parsing error, stop; do not remove safeguards or run partial statements. Expected PASS_TRANSFORMATIONS with UTC timestamp. SQL checks exact account/entitlement fingerprints and inventory, all FK relationships, initializes security, expires unanswered requests, revokes tokens, preserves UsersT TimeStamp explicitly. Transaction rolls back on exception/warning if block executes normally. No automatic retry. Capture timestamp and errors without sensitive records.
6. Run P04_Production_Data_Validation.sql in V2. Expect 74 row counts; compare each to fresh source: same except LoginVerificationT and FTPrivacyUnlockT zero, UserSubscriptionT +2, UserSecurityT +17, AdminTransferStateT +1, other target-only zero; AdminSubscriptionGrantT absent. All 62 FK counts zero; all named checks PASS; compare candidate floors with source floors. November 29 expectation 22672 only if source unchanged. Validate unchanged data against private source and candidate exports (explicit column comparison; account hashes, timestamps, privacy, R2 refs, consent, promo usage, sequences), not merely counts. Verify reference/configuration data against approved staging policy. Keep raw data private. No application access until accepted. Record any differences and stop on unexplained discrepancy.
7. Before application acceptance, confirm separate fresh JWT secret and rollback boundary, production still suspended; local/staging access only as agreed. R2 object existence and hosted runtime checks remain pending. If fail before accepted writes, retain diagnostics, leave old source untouched; reset candidate only with approval. If any accepted writes occurred, no discard/reset; reconcile supported recovery or stop for forward repair. Genuine offline recovery was discontinued by owner; no claim of runtime recovery certification. Production deployment and release separately authorized. Existing production service and DB untouched by package creation.

## Installation rollback
Delete only these new package files if not used, preserving previous P04/PR009 evidence. Database recovery is separate as described above. Do not execute older offline SQL on hosted DB.
