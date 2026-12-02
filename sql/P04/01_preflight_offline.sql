-- Offline preflight only. Do not run migration unless all isolation and schema checks pass.
SELECT @@port AS Port, @@global.bind_address AS BindAddress, @@datadir AS DataDirectory, VERSION() AS Version;
SELECT TABLE_SCHEMA, COUNT(*) AS Tables FROM information_schema.TABLES WHERE TABLE_SCHEMA IN ('wa_p04_source','wa_p04_candidate','wa_p04_recovery') GROUP BY TABLE_SCHEMA;
SELECT 'wa_p04_source' AS DatabaseName, COUNT(*) AS TablesChecked, SUM(RowCount) AS ExactRows FROM (
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`ActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`AdminSubscriptionGrantT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`AppT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetCardT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetDescriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetEstimateAllowanceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetInT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetLeaseRentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetLoanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetMyInvestmentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetMyMoneyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetOutT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetRecurrenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`BudgetSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`ConsentTextVersionsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTContactEmailVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTContactT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTEventPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTEventT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTFamilyTreeActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTFamilyTreePersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTFamilyTreeUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTImageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTNetworkT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTNetworkVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTNotificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTParentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPartnerT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPersonMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPersonPrivacyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPetT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPrivacyAttemptT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPrivacyRequestT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTPrivacyUnlockT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTRecordArchiveT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTSiblingT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FTTreeMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`FamilyTreeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`InterestEarnedT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`LoginVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`NotificationConsentHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`NotificationHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`NotificationPreferencesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`NotificationSuppressionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`PromoCodeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`PromoRedemptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`SubscriptionPlanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`SystemSettingsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`TNNADeviceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`TNNARefreshTokenT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`TNNAUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`TNNAVersionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`TrackUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`UserAgreementHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`UserSequenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`UserSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`UserUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`UsersT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`WeightActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`WeightsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`etfActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`etfCategoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_source`.`etfSymbolT`
) AS counts;
SELECT 'wa_p04_candidate' AS DatabaseName, COUNT(*) AS TablesChecked, SUM(RowCount) AS ExactRows FROM (
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`ActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`AdminTransferAuditT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`AdminTransferStateT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`AppT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetCardT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetDescriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetInT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetLeaseRentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetLoanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetMyInvestmentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetMyMoneyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetOutT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetRecurrenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`BudgetSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`ConsentTextVersionsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTContactEmailVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTContactT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTEventPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTEventT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTFamilyTreeActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTFamilyTreePersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTFamilyTreeUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTImageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTNetworkT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTNetworkVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTNotificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTParentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPartnerT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPersonMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPersonPrivacyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPetT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPrivacyAttemptT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPrivacyRequestT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTPrivacyUnlockT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTRecordArchiveT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTSiblingT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FTTreeMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`FamilyTreeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`InterestEarnedT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`LoginIpRateT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`LoginRateT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`LoginVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`NotificationConsentHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`NotificationHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`NotificationPreferencesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`NotificationSuppressionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`PasswordResetRateT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`PasswordResetT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`PromoCodeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`PromoRedemptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`SubscriptionPlanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`SystemSettingsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`TNNADeviceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`TNNARefreshTokenT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`TNNAUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`TNNAVersionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`TrackUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UserAgreementHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UserSecurityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UserSequenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UserSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UserUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`UsersT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`WebRefreshTokenT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`WebSessionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`WeightActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`WeightsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`etfActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`etfCategoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_candidate`.`etfSymbolT`
) AS counts;
SELECT 'wa_p04_recovery' AS DatabaseName, COUNT(*) AS TablesChecked, SUM(RowCount) AS ExactRows FROM (
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`ActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`AdminSubscriptionGrantT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`AppT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetCardT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetDescriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetEstimateAllowanceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetInT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetLeaseRentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetLoanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetMyInvestmentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetMyMoneyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetOutT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetRecurrenceMonthlyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetRecurrenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetRecurrenceWeeklyDayT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`BudgetSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`ConsentTextVersionsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTContactEmailVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTContactT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTEventPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTEventT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTFamilyTreeActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTFamilyTreePersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTFamilyTreeUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTImageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTNetworkT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTNetworkVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTNotificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTParentT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPartnerT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPersonMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPersonPrivacyT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPersonT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPetT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPrivacyAttemptT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPrivacyRequestT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTPrivacyUnlockT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTRecordArchiveT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTSiblingT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FTTreeMergeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`FamilyTreeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`InterestEarnedT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`LoginVerificationT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`NotificationConsentHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`NotificationHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`NotificationPreferencesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`NotificationSuppressionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`PromoCodeT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`PromoRedemptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`SubscriptionPlanT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`SystemSettingsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`TNNADeviceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`TNNARefreshTokenT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`TNNAUserT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`TNNAVersionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`TrackUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`UserAgreementHistoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`UserSequenceT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`UserSubscriptionT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`UserUsageT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`UsersT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`WeightActivitiesT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`WeightsT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`etfActivityT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`etfCategoryT`
UNION ALL
SELECT COUNT(*) AS RowCount FROM `wa_p04_recovery`.`etfSymbolT`
) AS counts;
