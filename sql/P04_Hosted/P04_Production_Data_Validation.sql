-- Read-only candidate validation. Run before any application access.
SET SESSION time_zone = '+00:00';
SET SESSION group_concat_max_len = 1048576;
SELECT 'wapps_production_v2' AS Target, CURRENT_USER() AS ConnectedAccount, VERSION() AS Version, @@foreign_key_checks AS FKChecks;

-- Compare all rows against fresh source counts plus approved deltas.
SELECT 'ActivitiesT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`ActivitiesT`
UNION ALL
SELECT 'AdminTransferAuditT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`AdminTransferAuditT`
UNION ALL
SELECT 'AdminTransferStateT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`AdminTransferStateT`
UNION ALL
SELECT 'AppT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`AppT`
UNION ALL
SELECT 'BudgetCardT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetCardT`
UNION ALL
SELECT 'BudgetDescriptionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetDescriptionT`
UNION ALL
SELECT 'BudgetEstimateAllowanceT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetEstimateAllowanceT`
UNION ALL
SELECT 'BudgetInT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetInT`
UNION ALL
SELECT 'BudgetLeaseRentT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetLeaseRentT`
UNION ALL
SELECT 'BudgetLoanT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetLoanT`
UNION ALL
SELECT 'BudgetMyInvestmentT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetMyInvestmentT`
UNION ALL
SELECT 'BudgetMyMoneyT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetMyMoneyT`
UNION ALL
SELECT 'BudgetOutT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetOutT`
UNION ALL
SELECT 'BudgetRecurrenceMonthlyDayT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetRecurrenceMonthlyDayT`
UNION ALL
SELECT 'BudgetRecurrenceT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetRecurrenceT`
UNION ALL
SELECT 'BudgetRecurrenceWeeklyDayT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetRecurrenceWeeklyDayT`
UNION ALL
SELECT 'BudgetSubscriptionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`BudgetSubscriptionT`
UNION ALL
SELECT 'ConsentTextVersionsT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`ConsentTextVersionsT`
UNION ALL
SELECT 'FTContactEmailVerificationT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTContactEmailVerificationT`
UNION ALL
SELECT 'FTContactT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTContactT`
UNION ALL
SELECT 'FTEventPersonT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTEventPersonT`
UNION ALL
SELECT 'FTEventT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTEventT`
UNION ALL
SELECT 'FTFamilyTreeActivityT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTFamilyTreeActivityT`
UNION ALL
SELECT 'FTFamilyTreePersonT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTFamilyTreePersonT`
UNION ALL
SELECT 'FTFamilyTreeUserT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTFamilyTreeUserT`
UNION ALL
SELECT 'FTImageT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTImageT`
UNION ALL
SELECT 'FTNetworkT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTNetworkT`
UNION ALL
SELECT 'FTNetworkVerificationT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTNetworkVerificationT`
UNION ALL
SELECT 'FTNotificationT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTNotificationT`
UNION ALL
SELECT 'FTParentT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTParentT`
UNION ALL
SELECT 'FTPartnerT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPartnerT`
UNION ALL
SELECT 'FTPersonMergeT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPersonMergeT`
UNION ALL
SELECT 'FTPersonPrivacyT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPersonPrivacyT`
UNION ALL
SELECT 'FTPersonT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPersonT`
UNION ALL
SELECT 'FTPetT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPetT`
UNION ALL
SELECT 'FTPrivacyAttemptT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPrivacyAttemptT`
UNION ALL
SELECT 'FTPrivacyRequestT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPrivacyRequestT`
UNION ALL
SELECT 'FTPrivacyUnlockT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTPrivacyUnlockT`
UNION ALL
SELECT 'FTRecordArchiveT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTRecordArchiveT`
UNION ALL
SELECT 'FTSiblingT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTSiblingT`
UNION ALL
SELECT 'FTTreeMergeT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FTTreeMergeT`
UNION ALL
SELECT 'FamilyTreeT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`FamilyTreeT`
UNION ALL
SELECT 'InterestEarnedT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`InterestEarnedT`
UNION ALL
SELECT 'LoginIpRateT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`LoginIpRateT`
UNION ALL
SELECT 'LoginRateT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`LoginRateT`
UNION ALL
SELECT 'LoginVerificationT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`LoginVerificationT`
UNION ALL
SELECT 'NotificationConsentHistoryT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`NotificationConsentHistoryT`
UNION ALL
SELECT 'NotificationHistoryT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`NotificationHistoryT`
UNION ALL
SELECT 'NotificationPreferencesT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`NotificationPreferencesT`
UNION ALL
SELECT 'NotificationSuppressionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`NotificationSuppressionT`
UNION ALL
SELECT 'PasswordResetRateT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`PasswordResetRateT`
UNION ALL
SELECT 'PasswordResetT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`PasswordResetT`
UNION ALL
SELECT 'PromoCodeT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`PromoCodeT`
UNION ALL
SELECT 'PromoRedemptionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`PromoRedemptionT`
UNION ALL
SELECT 'SubscriptionPlanT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`SubscriptionPlanT`
UNION ALL
SELECT 'SystemSettingsT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`SystemSettingsT`
UNION ALL
SELECT 'TNNADeviceT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`TNNADeviceT`
UNION ALL
SELECT 'TNNARefreshTokenT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`TNNARefreshTokenT`
UNION ALL
SELECT 'TNNAUserT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`TNNAUserT`
UNION ALL
SELECT 'TNNAVersionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`TNNAVersionT`
UNION ALL
SELECT 'TrackUsageT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`TrackUsageT`
UNION ALL
SELECT 'UserAgreementHistoryT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UserAgreementHistoryT`
UNION ALL
SELECT 'UserSecurityT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UserSecurityT`
UNION ALL
SELECT 'UserSequenceT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UserSequenceT`
UNION ALL
SELECT 'UserSubscriptionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UserSubscriptionT`
UNION ALL
SELECT 'UserUsageT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UserUsageT`
UNION ALL
SELECT 'UsersT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`UsersT`
UNION ALL
SELECT 'WebRefreshTokenT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`WebRefreshTokenT`
UNION ALL
SELECT 'WebSessionT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`WebSessionT`
UNION ALL
SELECT 'WeightActivitiesT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`WeightActivitiesT`
UNION ALL
SELECT 'WeightsT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`WeightsT`
UNION ALL
SELECT 'etfActivityT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`etfActivityT`
UNION ALL
SELECT 'etfCategoryT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`etfCategoryT`
UNION ALL
SELECT 'etfSymbolT' AS TableName, COUNT(*) AS ActualRows FROM `wapps_production_v2`.`etfSymbolT`;

-- Each of the 62 orphan counts must be zero.
SELECT 'ActivitiesT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`ActivitiesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_app_plan' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`AppT` x WHERE x.`MinimumPlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`MinimumPlanID` = y.`PlanID`)) AS Violations
UNION ALL
SELECT 'fk_card_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetCardT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_description_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetDescriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_estimate_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_estimate_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_budgetin_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetInT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_budgetin_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetInT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_leaserent_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLeaseRentT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_leaserent_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLeaseRentT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_loan_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLoanT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_loan_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLoanT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_BudgetMyInvestmentT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetMyInvestmentT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_BudgetMyMoneyT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetMyMoneyT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_budgetout_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetOutT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_budgetout_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetOutT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_monthday_recurrence' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceMonthlyDayT` x WHERE x.`RecurrenceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID`)) AS Violations
UNION ALL
SELECT 'fk_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_weekday_recurrence' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceWeeklyDayT` x WHERE x.`RecurrenceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID`)) AS Violations
UNION ALL
SELECT 'fk_subscription_recurrence_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetSubscriptionT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_subscription_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetSubscriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_etfActivity_category' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`etfCategoryID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfCategoryT` y WHERE x.`etfCategoryID` = y.`etfCategoryID`)) AS Violations
UNION ALL
SELECT 'fk_etfActivity_symbol' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`etfSymbolID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfSymbolT` y WHERE x.`etfSymbolID` = y.`etfSymbolID`)) AS Violations
UNION ALL
SELECT 'fk_etfActivity_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_etfCategory_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfCategoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_etfSymbol_category' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` x WHERE x.`etfCategoryID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfCategoryT` y WHERE x.`etfCategoryID` = y.`etfCategoryID`)) AS Violations
UNION ALL
SELECT 'fk_etfSymbol_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_FTSiblingT_CreatedBy' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`CreatedByUserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`CreatedByUserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_FTSiblingT_FamilyTree' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`FamilyTreeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FamilyTreeT` y WHERE x.`FamilyTreeID` = y.`FamilyTreeID`)) AS Violations
UNION ALL
SELECT 'FK_FTSiblingT_Person' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`PersonID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTPersonT` y WHERE x.`PersonID` = y.`PersonID`)) AS Violations
UNION ALL
SELECT 'FK_FTSiblingT_SiblingPerson' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`SiblingPersonID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTPersonT` y WHERE x.`SiblingPersonID` = y.`PersonID`)) AS Violations
UNION ALL
SELECT 'FK_FTSiblingT_UpdatedBy' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`UpdatedByUserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UpdatedByUserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'InterestEarnedT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`InterestEarnedT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_login_verification_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`LoginVerificationT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_NotificationConsentHistoryT_ConsentTextVersionsT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationConsentHistoryT` x WHERE x.`ConsentTextVersionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ConsentTextVersionsT` y WHERE x.`ConsentTextVersionID` = y.`ConsentTextVersionID`)) AS Violations
UNION ALL
SELECT 'FK_NotificationConsentHistoryT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationConsentHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_NotificationHistoryT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_NotificationPreferencesT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationPreferencesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_PasswordResetT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_promo_plan' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`PromoCodeT` x WHERE x.`PlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`PlanID` = y.`PlanID`)) AS Violations
UNION ALL
SELECT 'fk_promo_redemption_promo' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`PromoRedemptionT` x WHERE x.`PromoCodeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`PromoCodeT` y WHERE x.`PromoCodeID` = y.`PromoCodeID`)) AS Violations
UNION ALL
SELECT 'fk_promo_redemption_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`PromoRedemptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_TNNADeviceT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`TNNADeviceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_TNNARefreshTokenT_DeviceT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`TNNARefreshTokenT` x WHERE x.`DeviceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`TNNADeviceT` y WHERE x.`DeviceID` = y.`DeviceID`)) AS Violations
UNION ALL
SELECT 'FK_TNNARefreshTokenT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`TNNARefreshTokenT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_TNNAUserT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`TNNAUserT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'TrackUsageT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`TrackUsageT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_UserAgreementHistoryT_ConsentTextVersionsT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserAgreementHistoryT` x WHERE x.`ConsentTextVersionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ConsentTextVersionsT` y WHERE x.`ConsentTextVersionID` = y.`ConsentTextVersionID`)) AS Violations
UNION ALL
SELECT 'FK_UserAgreementHistoryT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserAgreementHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_UserSecurityT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSecurityT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'UserSequenceT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSequenceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_user_subscription_plan' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`PlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`PlanID` = y.`PlanID`)) AS Violations
UNION ALL
SELECT 'fk_user_subscription_promo' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`PromoCodeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`PromoCodeT` y WHERE x.`PromoCodeID` = y.`PromoCodeID`)) AS Violations
UNION ALL
SELECT 'fk_user_subscription_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'fk_usage_app' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserUsageT` x WHERE x.`AppID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`AppT` y WHERE x.`AppID` = y.`AppID`)) AS Violations
UNION ALL
SELECT 'fk_usage_user' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`UserUsageT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'FK_WebRefreshTokenT_Session' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WebRefreshTokenT` x WHERE x.`WebSessionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WebSessionT` y WHERE x.`WebSessionID` = y.`WebSessionID`)) AS Violations
UNION ALL
SELECT 'FK_WebSessionT_UsersT' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WebSessionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'WeightActivitiesT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`WeightID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightsT` y WHERE x.`WeightID` = y.`WeightID`)) AS Violations
UNION ALL
SELECT 'WeightActivitiesT_ibfk_2' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`ActivityID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ActivitiesT` y WHERE x.`ActivityID` = y.`ActivityID`)) AS Violations
UNION ALL
SELECT 'WeightActivitiesT_ibfk_3' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations
UNION ALL
SELECT 'WeightsT_ibfk_1' AS CheckName, (SELECT COUNT(*) FROM `wapps_production_v2`.`WeightsT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) AS Violations;

-- Every result must be PASS.
SELECT 'Admin transfer initialization' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`AdminTransferStateT`) = 1 AND EXISTS (SELECT 1 FROM `wapps_production_v2`.`AdminTransferStateT` WHERE ControlID = 1 AND `InitiatorUserID` IS NULL AND `InitiatorUserName` IS NULL AND `InitiatorSessionPublicID` IS NULL AND `TargetUserID` IS NULL AND `TargetUserName` IS NULL AND `TokenHash` IS NULL AND `CreatedAt` IS NULL AND `ExpiresAt` IS NULL AND `CompletedAt` IS NULL AND `CancelledAt` IS NULL))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 1' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 1 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 40' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 40 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2030-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 42' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 42 AND `PlanID` <=> 3 AND `AccessType` <=> 'PROMO' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2026-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> 1) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 43' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 43 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 44' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 44 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-20' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 45' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 45 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-19' AND `EndDate` <=> '2026-10-19' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 48' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 48 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-16' AND `EndDate` <=> '2026-10-16' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 49' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 49 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-21' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 51' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 51 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-22' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 52' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 52 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 53' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 53 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-26' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 54' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 54 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 55' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 55 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2026-10-29' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 56' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 56 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 57' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 57 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-04' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 58' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 58 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-10' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'Subscription matrix ID 61' AS CheckName, IF(COALESCE((((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 61 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'ActivitiesT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ActivitiesT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='ActivitiesT' WHERE x.`UserActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserActivityID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetCardT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetCardT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetCardT' WHERE x.`UserCardID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserCardID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetDescriptionT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetDescriptionT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetDescriptionT' WHERE x.`UserDescriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserDescriptionID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetEstimateAllowanceT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetEstimateAllowanceT' WHERE x.`UserEstimateID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEstimateID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetInT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetInT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetInT' WHERE x.`UserInID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetLeaseRentT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetLeaseRentT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLeaseRentT' WHERE x.`UserLeaseRentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLeaseRentID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetLoanT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetLoanT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLoanT' WHERE x.`UserLoanID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLoanID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetMyInvestmentT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetMyInvestmentT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyInvestmentT' WHERE x.`UserInvestmentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInvestmentID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetMyMoneyT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetMyMoneyT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyMoneyT' WHERE x.`UserMoneyID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserMoneyID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetOutT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetOutT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetOutT' WHERE x.`UserOutID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserOutID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetRecurrenceT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetRecurrenceT' WHERE x.`UserRecurrenceID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserRecurrenceID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'BudgetSubscriptionT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetSubscriptionT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetSubscriptionT' WHERE x.`UserSubscriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserSubscriptionID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'InterestEarnedT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`InterestEarnedT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='InterestEarnedT' WHERE x.`UserIntErndID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserIntErndID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'WeightsT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightsT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='WeightsT' WHERE x.`UserWeightID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserWeightID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'etfActivityT: sequence floor' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='etfActivityT' WHERE x.`UserEtfActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEtfActivityID`))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'WeightActivitiesT: ownership WeightID' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightActivitiesT` x LEFT JOIN `wapps_production_v2`.`WeightsT` y ON x.`WeightID`=y.`WeightID` WHERE x.`WeightID` IS NOT NULL AND (y.`WeightID` IS NULL OR NOT (x.UserID <=> y.UserID))))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'WeightActivitiesT: ownership ActivityID' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightActivitiesT` x LEFT JOIN `wapps_production_v2`.`ActivitiesT` y ON x.`ActivityID`=y.`ActivityID` WHERE x.`ActivityID` IS NOT NULL AND (y.`ActivityID` IS NULL OR NOT (x.UserID <=> y.UserID))))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'etfActivityT: ownership etfCategoryID' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID))))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'etfActivityT: ownership etfSymbolID' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`etfSymbolT` y ON x.`etfSymbolID`=y.`etfSymbolID` WHERE x.`etfSymbolID` IS NOT NULL AND (y.`etfSymbolID` IS NULL OR NOT (x.UserID <=> y.UserID))))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'etfSymbolT: ownership etfCategoryID' AS CheckName, IF(COALESCE(((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfSymbolT` x LEFT JOIN `wapps_production_v2`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID))))),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'AdminTransferAuditT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`AdminTransferAuditT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'FTPrivacyUnlockT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTPrivacyUnlockT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'LoginIpRateT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginIpRateT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'LoginRateT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginRateT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'LoginVerificationT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginVerificationT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'PasswordResetRateT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetRateT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'PasswordResetT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'WebRefreshTokenT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebRefreshTokenT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'WebSessionT empty' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebSessionT`)=0),0),'PASS','FAIL') AS Result
UNION ALL
SELECT '17 accounts' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT`)=17),0),'PASS','FAIL') AS Result
UNION ALL
SELECT '17 subscriptions' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT`)=17),0),'PASS','FAIL') AS Result
UNION ALL
SELECT '17 security records' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSecurityT` WHERE SecurityVersion=1)=17),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'sole administrator' AS CheckName, IF(COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE IsAdministrator<>0)=1 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE IsAdministrator=1 AND UserID=1 AND LOWER(TRIM(UserName))='sthink')=1),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'refresh revoked' AS CheckName, IF(COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`TNNARefreshTokenT` WHERE RevokedAt IS NULL)),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'FTContactEmailVerificationT no valid unanswered' AS CheckName, IF(COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTContactEmailVerificationT` WHERE RespondedAt IS NULL AND ExpiresAt>=UTC_TIMESTAMP())),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'FTNetworkVerificationT no valid unanswered' AS CheckName, IF(COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTNetworkVerificationT` WHERE RespondedAt IS NULL AND ExpiresAt>=UTC_TIMESTAMP())),0),'PASS','FAIL') AS Result
UNION ALL
SELECT 'FTPrivacyRequestT no valid unanswered' AS CheckName, IF(COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTPrivacyRequestT` WHERE RespondedAt IS NULL AND ExpiresAt>=UTC_TIMESTAMP())),0),'PASS','FAIL') AS Result;

SELECT TABLE_NAME, AUTO_INCREMENT AS CandidateFloor FROM information_schema.TABLES WHERE TABLE_SCHEMA='wapps_production_v2' AND AUTO_INCREMENT IS NOT NULL ORDER BY TABLE_NAME;
