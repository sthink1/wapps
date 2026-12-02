-- Offline validation: expect no failures. Exact row counts are snapshot-dependent.
SELECT TABLE_SCHEMA, COUNT(*) AS Tables FROM information_schema.TABLES WHERE TABLE_SCHEMA IN ('wa_p04_source','wa_p04_candidate') GROUP BY TABLE_SCHEMA;
SELECT s.TABLE_NAME, s.AUTO_INCREMENT AS SourceFloor, c.AUTO_INCREMENT AS CandidateFloor
FROM information_schema.TABLES s JOIN information_schema.TABLES c ON c.TABLE_NAME=s.TABLE_NAME AND c.TABLE_SCHEMA='wa_p04_candidate'
WHERE s.TABLE_SCHEMA='wa_p04_source' AND s.AUTO_INCREMENT IS NOT NULL AND c.AUTO_INCREMENT IS NOT NULL AND c.AUTO_INCREMENT<s.AUTO_INCREMENT;
SELECT 'ActivitiesT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`ActivitiesT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`ActivitiesT`) AS CandidateRows
UNION ALL
SELECT 'AdminSubscriptionGrantT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`AdminSubscriptionGrantT`) AS SourceRows, 0 AS CandidateRows
UNION ALL
SELECT 'AdminTransferAuditT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferAuditT`) AS CandidateRows
UNION ALL
SELECT 'AdminTransferStateT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferStateT`) AS CandidateRows
UNION ALL
SELECT 'AppT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`AppT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`AppT`) AS CandidateRows
UNION ALL
SELECT 'BudgetCardT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetCardT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetCardT`) AS CandidateRows
UNION ALL
SELECT 'BudgetDescriptionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetDescriptionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetDescriptionT`) AS CandidateRows
UNION ALL
SELECT 'BudgetEstimateAllowanceT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetEstimateAllowanceT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT`) AS CandidateRows
UNION ALL
SELECT 'BudgetInT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetInT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetInT`) AS CandidateRows
UNION ALL
SELECT 'BudgetLeaseRentT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLeaseRentT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLeaseRentT`) AS CandidateRows
UNION ALL
SELECT 'BudgetLoanT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLoanT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLoanT`) AS CandidateRows
UNION ALL
SELECT 'BudgetMyInvestmentT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyInvestmentT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyInvestmentT`) AS CandidateRows
UNION ALL
SELECT 'BudgetMyMoneyT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyMoneyT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyMoneyT`) AS CandidateRows
UNION ALL
SELECT 'BudgetOutT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetOutT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetOutT`) AS CandidateRows
UNION ALL
SELECT 'BudgetRecurrenceMonthlyDayT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT`) AS CandidateRows
UNION ALL
SELECT 'BudgetRecurrenceT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceT`) AS CandidateRows
UNION ALL
SELECT 'BudgetRecurrenceWeeklyDayT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT`) AS CandidateRows
UNION ALL
SELECT 'BudgetSubscriptionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetSubscriptionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetSubscriptionT`) AS CandidateRows
UNION ALL
SELECT 'ConsentTextVersionsT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`ConsentTextVersionsT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`ConsentTextVersionsT`) AS CandidateRows
UNION ALL
SELECT 'FTContactEmailVerificationT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactEmailVerificationT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactEmailVerificationT`) AS CandidateRows
UNION ALL
SELECT 'FTContactT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactT`) AS CandidateRows
UNION ALL
SELECT 'FTEventPersonT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventPersonT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventPersonT`) AS CandidateRows
UNION ALL
SELECT 'FTEventT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventT`) AS CandidateRows
UNION ALL
SELECT 'FTFamilyTreeActivityT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeActivityT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeActivityT`) AS CandidateRows
UNION ALL
SELECT 'FTFamilyTreePersonT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreePersonT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreePersonT`) AS CandidateRows
UNION ALL
SELECT 'FTFamilyTreeUserT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeUserT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeUserT`) AS CandidateRows
UNION ALL
SELECT 'FTImageT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTImageT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTImageT`) AS CandidateRows
UNION ALL
SELECT 'FTNetworkT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkT`) AS CandidateRows
UNION ALL
SELECT 'FTNetworkVerificationT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkVerificationT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkVerificationT`) AS CandidateRows
UNION ALL
SELECT 'FTNotificationT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTNotificationT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNotificationT`) AS CandidateRows
UNION ALL
SELECT 'FTParentT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTParentT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTParentT`) AS CandidateRows
UNION ALL
SELECT 'FTPartnerT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPartnerT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPartnerT`) AS CandidateRows
UNION ALL
SELECT 'FTPersonMergeT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonMergeT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonMergeT`) AS CandidateRows
UNION ALL
SELECT 'FTPersonPrivacyT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonPrivacyT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonPrivacyT`) AS CandidateRows
UNION ALL
SELECT 'FTPersonT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonT`) AS CandidateRows
UNION ALL
SELECT 'FTPetT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPetT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPetT`) AS CandidateRows
UNION ALL
SELECT 'FTPrivacyAttemptT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyAttemptT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyAttemptT`) AS CandidateRows
UNION ALL
SELECT 'FTPrivacyRequestT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyRequestT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyRequestT`) AS CandidateRows
UNION ALL
SELECT 'FTPrivacyUnlockT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyUnlockT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyUnlockT`) AS CandidateRows
UNION ALL
SELECT 'FTRecordArchiveT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTRecordArchiveT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTRecordArchiveT`) AS CandidateRows
UNION ALL
SELECT 'FTSiblingT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTSiblingT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTSiblingT`) AS CandidateRows
UNION ALL
SELECT 'FTTreeMergeT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FTTreeMergeT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FTTreeMergeT`) AS CandidateRows
UNION ALL
SELECT 'FamilyTreeT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`FamilyTreeT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`FamilyTreeT`) AS CandidateRows
UNION ALL
SELECT 'InterestEarnedT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`InterestEarnedT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`InterestEarnedT`) AS CandidateRows
UNION ALL
SELECT 'LoginIpRateT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginIpRateT`) AS CandidateRows
UNION ALL
SELECT 'LoginRateT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginRateT`) AS CandidateRows
UNION ALL
SELECT 'LoginVerificationT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`LoginVerificationT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginVerificationT`) AS CandidateRows
UNION ALL
SELECT 'NotificationConsentHistoryT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationConsentHistoryT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationConsentHistoryT`) AS CandidateRows
UNION ALL
SELECT 'NotificationHistoryT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationHistoryT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationHistoryT`) AS CandidateRows
UNION ALL
SELECT 'NotificationPreferencesT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationPreferencesT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationPreferencesT`) AS CandidateRows
UNION ALL
SELECT 'NotificationSuppressionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationSuppressionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationSuppressionT`) AS CandidateRows
UNION ALL
SELECT 'PasswordResetRateT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetRateT`) AS CandidateRows
UNION ALL
SELECT 'PasswordResetT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetT`) AS CandidateRows
UNION ALL
SELECT 'PromoCodeT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`PromoCodeT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoCodeT`) AS CandidateRows
UNION ALL
SELECT 'PromoRedemptionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`PromoRedemptionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoRedemptionT`) AS CandidateRows
UNION ALL
SELECT 'SubscriptionPlanT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`SubscriptionPlanT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`SubscriptionPlanT`) AS CandidateRows
UNION ALL
SELECT 'SystemSettingsT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`SystemSettingsT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`SystemSettingsT`) AS CandidateRows
UNION ALL
SELECT 'TNNADeviceT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`TNNADeviceT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNADeviceT`) AS CandidateRows
UNION ALL
SELECT 'TNNARefreshTokenT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`TNNARefreshTokenT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNARefreshTokenT`) AS CandidateRows
UNION ALL
SELECT 'TNNAUserT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAUserT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAUserT`) AS CandidateRows
UNION ALL
SELECT 'TNNAVersionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAVersionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAVersionT`) AS CandidateRows
UNION ALL
SELECT 'TrackUsageT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`TrackUsageT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`TrackUsageT`) AS CandidateRows
UNION ALL
SELECT 'UserAgreementHistoryT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`UserAgreementHistoryT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UserAgreementHistoryT`) AS CandidateRows
UNION ALL
SELECT 'UserSecurityT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSecurityT`) AS CandidateRows
UNION ALL
SELECT 'UserSequenceT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`UserSequenceT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSequenceT`) AS CandidateRows
UNION ALL
SELECT 'UserSubscriptionT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`UserSubscriptionT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT`) AS CandidateRows
UNION ALL
SELECT 'UserUsageT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`UserUsageT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UserUsageT`) AS CandidateRows
UNION ALL
SELECT 'UsersT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`UsersT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`UsersT`) AS CandidateRows
UNION ALL
SELECT 'WebRefreshTokenT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`WebRefreshTokenT`) AS CandidateRows
UNION ALL
SELECT 'WebSessionT' AS TableName, 0 AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`WebSessionT`) AS CandidateRows
UNION ALL
SELECT 'WeightActivitiesT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`WeightActivitiesT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightActivitiesT`) AS CandidateRows
UNION ALL
SELECT 'WeightsT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`WeightsT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightsT`) AS CandidateRows
UNION ALL
SELECT 'etfActivityT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`etfActivityT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`etfActivityT`) AS CandidateRows
UNION ALL
SELECT 'etfCategoryT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`etfCategoryT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`etfCategoryT`) AS CandidateRows
UNION ALL
SELECT 'etfSymbolT' AS TableName, (SELECT COUNT(*) FROM `wa_p04_source`.`etfSymbolT`) AS SourceRows, (SELECT COUNT(*) FROM `wa_p04_candidate`.`etfSymbolT`) AS CandidateRows;
SELECT 'ActivitiesT.ActivitiesT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`ActivitiesT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'AppT.fk_app_plan' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`AppT` x LEFT JOIN `wa_p04_candidate`.`SubscriptionPlanT` y ON x.`MinimumPlanID`=y.`PlanID` WHERE x.`MinimumPlanID` IS NOT NULL AND y.`PlanID` IS NULL
UNION ALL
SELECT 'BudgetCardT.fk_card_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetCardT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetDescriptionT.fk_description_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetDescriptionT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetEstimateAllowanceT.fk_estimate_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetEstimateAllowanceT.fk_estimate_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetInT.fk_budgetin_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetInT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetInT.fk_budgetin_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetInT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetLeaseRentT.fk_leaserent_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetLeaseRentT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetLeaseRentT.fk_leaserent_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetLeaseRentT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetLoanT.fk_loan_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetLoanT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetLoanT.fk_loan_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetLoanT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetMyInvestmentT.FK_BudgetMyInvestmentT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetMyInvestmentT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetMyMoneyT.FK_BudgetMyMoneyT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetMyMoneyT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetOutT.fk_budgetout_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetOutT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetOutT.fk_budgetout_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetOutT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetRecurrenceMonthlyDayT.fk_monthday_recurrence' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` WHERE x.`RecurrenceID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetRecurrenceT.fk_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetRecurrenceT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'BudgetRecurrenceWeeklyDayT.fk_weekday_recurrence' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` WHERE x.`RecurrenceID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetSubscriptionT.fk_subscription_recurrence_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` y ON x.`RecurrenceID`=y.`RecurrenceID` AND x.`UserID`=y.`UserID` WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND y.`RecurrenceID` IS NULL
UNION ALL
SELECT 'BudgetSubscriptionT.fk_subscription_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`BudgetSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'etfActivityT.fk_etfActivity_category' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND y.`etfCategoryID` IS NULL
UNION ALL
SELECT 'etfActivityT.fk_etfActivity_symbol' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`etfSymbolT` y ON x.`etfSymbolID`=y.`etfSymbolID` WHERE x.`etfSymbolID` IS NOT NULL AND y.`etfSymbolID` IS NULL
UNION ALL
SELECT 'etfActivityT.fk_etfActivity_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'etfCategoryT.fk_etfCategory_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfCategoryT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'etfSymbolT.fk_etfSymbol_category' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfSymbolT` x LEFT JOIN `wa_p04_candidate`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND y.`etfCategoryID` IS NULL
UNION ALL
SELECT 'etfSymbolT.fk_etfSymbol_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`etfSymbolT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'FTSiblingT.FK_FTSiblingT_CreatedBy' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`FTSiblingT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`CreatedByUserID`=y.`UserID` WHERE x.`CreatedByUserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'FTSiblingT.FK_FTSiblingT_FamilyTree' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`FTSiblingT` x LEFT JOIN `wa_p04_candidate`.`FamilyTreeT` y ON x.`FamilyTreeID`=y.`FamilyTreeID` WHERE x.`FamilyTreeID` IS NOT NULL AND y.`FamilyTreeID` IS NULL
UNION ALL
SELECT 'FTSiblingT.FK_FTSiblingT_Person' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`FTSiblingT` x LEFT JOIN `wa_p04_candidate`.`FTPersonT` y ON x.`PersonID`=y.`PersonID` WHERE x.`PersonID` IS NOT NULL AND y.`PersonID` IS NULL
UNION ALL
SELECT 'FTSiblingT.FK_FTSiblingT_SiblingPerson' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`FTSiblingT` x LEFT JOIN `wa_p04_candidate`.`FTPersonT` y ON x.`SiblingPersonID`=y.`PersonID` WHERE x.`SiblingPersonID` IS NOT NULL AND y.`PersonID` IS NULL
UNION ALL
SELECT 'FTSiblingT.FK_FTSiblingT_UpdatedBy' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`FTSiblingT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UpdatedByUserID`=y.`UserID` WHERE x.`UpdatedByUserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'InterestEarnedT.InterestEarnedT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`InterestEarnedT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'LoginVerificationT.fk_login_verification_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`LoginVerificationT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'NotificationConsentHistoryT.FK_NotificationConsentHistoryT_ConsentTextVersionsT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`NotificationConsentHistoryT` x LEFT JOIN `wa_p04_candidate`.`ConsentTextVersionsT` y ON x.`ConsentTextVersionID`=y.`ConsentTextVersionID` WHERE x.`ConsentTextVersionID` IS NOT NULL AND y.`ConsentTextVersionID` IS NULL
UNION ALL
SELECT 'NotificationConsentHistoryT.FK_NotificationConsentHistoryT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`NotificationConsentHistoryT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'NotificationHistoryT.FK_NotificationHistoryT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`NotificationHistoryT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'NotificationPreferencesT.FK_NotificationPreferencesT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`NotificationPreferencesT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'PasswordResetT.FK_PasswordResetT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`PasswordResetT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'PromoCodeT.fk_promo_plan' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`PromoCodeT` x LEFT JOIN `wa_p04_candidate`.`SubscriptionPlanT` y ON x.`PlanID`=y.`PlanID` WHERE x.`PlanID` IS NOT NULL AND y.`PlanID` IS NULL
UNION ALL
SELECT 'PromoRedemptionT.fk_promo_redemption_promo' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`PromoRedemptionT` x LEFT JOIN `wa_p04_candidate`.`PromoCodeT` y ON x.`PromoCodeID`=y.`PromoCodeID` WHERE x.`PromoCodeID` IS NOT NULL AND y.`PromoCodeID` IS NULL
UNION ALL
SELECT 'PromoRedemptionT.fk_promo_redemption_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`PromoRedemptionT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'TNNADeviceT.FK_TNNADeviceT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`TNNADeviceT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'TNNARefreshTokenT.FK_TNNARefreshTokenT_DeviceT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`TNNARefreshTokenT` x LEFT JOIN `wa_p04_candidate`.`TNNADeviceT` y ON x.`DeviceID`=y.`DeviceID` WHERE x.`DeviceID` IS NOT NULL AND y.`DeviceID` IS NULL
UNION ALL
SELECT 'TNNARefreshTokenT.FK_TNNARefreshTokenT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`TNNARefreshTokenT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'TNNAUserT.FK_TNNAUserT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`TNNAUserT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'TrackUsageT.TrackUsageT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`TrackUsageT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'UserAgreementHistoryT.FK_UserAgreementHistoryT_ConsentTextVersionsT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserAgreementHistoryT` x LEFT JOIN `wa_p04_candidate`.`ConsentTextVersionsT` y ON x.`ConsentTextVersionID`=y.`ConsentTextVersionID` WHERE x.`ConsentTextVersionID` IS NOT NULL AND y.`ConsentTextVersionID` IS NULL
UNION ALL
SELECT 'UserAgreementHistoryT.FK_UserAgreementHistoryT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserAgreementHistoryT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'UserSecurityT.FK_UserSecurityT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserSecurityT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'UserSequenceT.UserSequenceT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserSequenceT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'UserSubscriptionT.fk_user_subscription_plan' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`SubscriptionPlanT` y ON x.`PlanID`=y.`PlanID` WHERE x.`PlanID` IS NOT NULL AND y.`PlanID` IS NULL
UNION ALL
SELECT 'UserSubscriptionT.fk_user_subscription_promo' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`PromoCodeT` y ON x.`PromoCodeID`=y.`PromoCodeID` WHERE x.`PromoCodeID` IS NOT NULL AND y.`PromoCodeID` IS NULL
UNION ALL
SELECT 'UserSubscriptionT.fk_user_subscription_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'UserUsageT.fk_usage_app' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserUsageT` x LEFT JOIN `wa_p04_candidate`.`AppT` y ON x.`AppID`=y.`AppID` WHERE x.`AppID` IS NOT NULL AND y.`AppID` IS NULL
UNION ALL
SELECT 'UserUsageT.fk_usage_user' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`UserUsageT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'WebRefreshTokenT.FK_WebRefreshTokenT_Session' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WebRefreshTokenT` x LEFT JOIN `wa_p04_candidate`.`WebSessionT` y ON x.`WebSessionID`=y.`WebSessionID` WHERE x.`WebSessionID` IS NOT NULL AND y.`WebSessionID` IS NULL
UNION ALL
SELECT 'WebSessionT.FK_WebSessionT_UsersT' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WebSessionT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'WeightActivitiesT.WeightActivitiesT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WeightActivitiesT` x LEFT JOIN `wa_p04_candidate`.`WeightsT` y ON x.`WeightID`=y.`WeightID` WHERE x.`WeightID` IS NOT NULL AND y.`WeightID` IS NULL
UNION ALL
SELECT 'WeightActivitiesT.WeightActivitiesT_ibfk_2' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WeightActivitiesT` x LEFT JOIN `wa_p04_candidate`.`ActivitiesT` y ON x.`ActivityID`=y.`ActivityID` WHERE x.`ActivityID` IS NOT NULL AND y.`ActivityID` IS NULL
UNION ALL
SELECT 'WeightActivitiesT.WeightActivitiesT_ibfk_3' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WeightActivitiesT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL
UNION ALL
SELECT 'WeightsT.WeightsT_ibfk_1' AS FKName, COUNT(*) AS Orphans FROM `wa_p04_candidate`.`WeightsT` x LEFT JOIN `wa_p04_candidate`.`UsersT` y ON x.`UserID`=y.`UserID` WHERE x.`UserID` IS NOT NULL AND y.`UserID` IS NULL;
