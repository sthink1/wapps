-- P04 hosted candidate transformations. Execute ONLY after approved freeze, backup,
-- successful data-only import and source-floor DDL (see INSTALL.md).
-- All writes explicitly target wapps_production_v2. Do not run twice.
SET SESSION time_zone = '+00:00';
SET SESSION sql_mode = 'STRICT_ALL_TABLES,NO_AUTO_VALUE_ON_ZERO,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET SESSION group_concat_max_len = 1048576;
SET SESSION foreign_key_checks = 1;
SET NAMES utf8mb4;
DELIMITER //
BEGIN NOT ATOMIC
    DECLARE cutover_utc DATETIME;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    DECLARE EXIT HANDLER FOR SQLWARNING
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SQL warning; migration stopped';
    END;
    START TRANSACTION;
    IF NOT COALESCE((SUBSTRING_INDEX(CURRENT_USER(),'@',1) = 'wapps_production_v2' AND VERSION() LIKE '12.3.4-MariaDB%'), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wrong account or database version';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wapps_production_v2' AND TABLE_TYPE = 'BASE TABLE' AND ENGINE = 'InnoDB') = 74 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wapps_production_v2') = 74 AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'wapps_production_v2') = 668 AND (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'wapps_production_v2') = 62),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'wapps_production_v2: inventory mismatch';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT(UserID,':',UserName) ORDER BY UserID SEPARATOR '|'),256) FROM `wapps_production_v2`.`UsersT`) = '4579f8d7c954218cc3d18ea9fcaf346b4b6896dba390b212cef7169436f7d204'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account identity drift: stop and reconcile';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT_WS(':',UserSubscriptionID,UserID,PlanID,AccessType,StartDate,COALESCE(CAST(EndDate AS CHAR),'~'),Active,COALESCE(CAST(PromoCodeID AS CHAR),'~')) ORDER BY UserSubscriptionID SEPARATOR '|'),256) FROM `wapps_production_v2`.`UserSubscriptionT`) = 'dffb8238022a6660e453ad64b2aa9e091e151cdfc4bc9fa18097bfc529927551'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription drift: stop and reconcile';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`AdminTransferAuditT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminTransferAuditT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`AdminTransferStateT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminTransferStateT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTPrivacyUnlockT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginIpRateT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginIpRateT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginRateT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginRateT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginVerificationT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetRateT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetRateT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSecurityT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSecurityT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebRefreshTokenT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebRefreshTokenT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebSessionT`) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebSessionT: expected empty before transformation';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT`) = 17 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT`) = 15 AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` WHERE IsAdministrator <> 0)), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unexpected imported account state';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE UserID=1 AND LOWER(TRIM(UserName))='sthink')=1), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Administrator identity mismatch';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`SubscriptionPlanT` WHERE (PlanID=3 AND PlanName='Platinum') OR (PlanID=4 AND PlanName='Diamond'))=2), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Plan mapping mismatch';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`ActivitiesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK ActivitiesT_ibfk_1';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`AppT` x WHERE x.`MinimumPlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`MinimumPlanID` = y.`PlanID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_app_plan';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetCardT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_card_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetDescriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_description_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_estimate_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_estimate_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetInT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_budgetin_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetInT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_budgetin_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLeaseRentT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_leaserent_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLeaseRentT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_leaserent_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLoanT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_loan_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetLoanT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_loan_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetMyInvestmentT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_BudgetMyInvestmentT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetMyMoneyT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_BudgetMyMoneyT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetOutT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_budgetout_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetOutT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_budgetout_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceMonthlyDayT` x WHERE x.`RecurrenceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_monthday_recurrence';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetRecurrenceWeeklyDayT` x WHERE x.`RecurrenceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_weekday_recurrence';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetSubscriptionT` x WHERE x.`RecurrenceID` IS NOT NULL AND x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` y WHERE x.`RecurrenceID` = y.`RecurrenceID` AND x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_subscription_recurrence_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`BudgetSubscriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_subscription_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`etfCategoryID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfCategoryT` y WHERE x.`etfCategoryID` = y.`etfCategoryID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfActivity_category';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`etfSymbolID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfSymbolT` y WHERE x.`etfSymbolID` = y.`etfSymbolID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfActivity_symbol';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfActivity_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfCategoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfCategory_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` x WHERE x.`etfCategoryID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfCategoryT` y WHERE x.`etfCategoryID` = y.`etfCategoryID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfSymbol_category';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_etfSymbol_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`CreatedByUserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`CreatedByUserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_FTSiblingT_CreatedBy';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`FamilyTreeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FamilyTreeT` y WHERE x.`FamilyTreeID` = y.`FamilyTreeID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_FTSiblingT_FamilyTree';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`PersonID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTPersonT` y WHERE x.`PersonID` = y.`PersonID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_FTSiblingT_Person';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`SiblingPersonID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`FTPersonT` y WHERE x.`SiblingPersonID` = y.`PersonID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_FTSiblingT_SiblingPerson';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`FTSiblingT` x WHERE x.`UpdatedByUserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UpdatedByUserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_FTSiblingT_UpdatedBy';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`InterestEarnedT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK InterestEarnedT_ibfk_1';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`LoginVerificationT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_login_verification_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationConsentHistoryT` x WHERE x.`ConsentTextVersionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ConsentTextVersionsT` y WHERE x.`ConsentTextVersionID` = y.`ConsentTextVersionID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_NotificationConsentHistoryT_ConsentTextVersionsT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationConsentHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_NotificationConsentHistoryT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_NotificationHistoryT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`NotificationPreferencesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_NotificationPreferencesT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PasswordResetT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_PasswordResetT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PromoCodeT` x WHERE x.`PlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`PlanID` = y.`PlanID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_promo_plan';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PromoRedemptionT` x WHERE x.`PromoCodeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`PromoCodeT` y WHERE x.`PromoCodeID` = y.`PromoCodeID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_promo_redemption_promo';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`PromoRedemptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_promo_redemption_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`TNNADeviceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_TNNADeviceT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`TNNARefreshTokenT` x WHERE x.`DeviceID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`TNNADeviceT` y WHERE x.`DeviceID` = y.`DeviceID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_TNNARefreshTokenT_DeviceT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`TNNARefreshTokenT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_TNNARefreshTokenT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`TNNAUserT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_TNNAUserT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`TrackUsageT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK TrackUsageT_ibfk_1';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserAgreementHistoryT` x WHERE x.`ConsentTextVersionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ConsentTextVersionsT` y WHERE x.`ConsentTextVersionID` = y.`ConsentTextVersionID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_UserAgreementHistoryT_ConsentTextVersionsT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserAgreementHistoryT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_UserAgreementHistoryT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSecurityT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_UserSecurityT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSequenceT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK UserSequenceT_ibfk_1';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`PlanID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`SubscriptionPlanT` y WHERE x.`PlanID` = y.`PlanID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_user_subscription_plan';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`PromoCodeID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`PromoCodeT` y WHERE x.`PromoCodeID` = y.`PromoCodeID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_user_subscription_promo';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_user_subscription_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserUsageT` x WHERE x.`AppID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`AppT` y WHERE x.`AppID` = y.`AppID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_usage_app';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserUsageT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK fk_usage_user';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebRefreshTokenT` x WHERE x.`WebSessionID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WebSessionT` y WHERE x.`WebSessionID` = y.`WebSessionID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_WebRefreshTokenT_Session';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WebSessionT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK FK_WebSessionT_UsersT';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`WeightID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightsT` y WHERE x.`WeightID` = y.`WeightID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK WeightActivitiesT_ibfk_1';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`ActivityID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ActivitiesT` y WHERE x.`ActivityID` = y.`ActivityID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK WeightActivitiesT_ibfk_2';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WeightActivitiesT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK WeightActivitiesT_ibfk_3';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`WeightsT` x WHERE x.`UserID` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`UsersT` y WHERE x.`UserID` = y.`UserID`)) = 0), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FK WeightsT_ibfk_1';
    END IF;
    SET cutover_utc = UTC_TIMESTAMP();
    UPDATE `wapps_production_v2`.`UsersT` SET IsAdministrator=1, `TimeStamp`=`TimeStamp` WHERE UserID=1;
    INSERT INTO `wapps_production_v2`.`AdminTransferStateT` (ControlID) VALUES (1);
    INSERT INTO `wapps_production_v2`.`UserSecurityT` (UserID, SecurityVersion, UpdatedAt)
        SELECT UserID, 1, cutover_utc FROM `wapps_production_v2`.`UsersT`;
    UPDATE `wapps_production_v2`.`FTContactEmailVerificationT` SET ExpiresAt=LEAST(ExpiresAt, DATE_SUB(cutover_utc, INTERVAL 1 SECOND))
        WHERE RespondedAt IS NULL AND ExpiresAt >= cutover_utc;
    UPDATE `wapps_production_v2`.`FTNetworkVerificationT` SET ExpiresAt=LEAST(ExpiresAt, DATE_SUB(cutover_utc, INTERVAL 1 SECOND))
        WHERE RespondedAt IS NULL AND ExpiresAt >= cutover_utc;
    UPDATE `wapps_production_v2`.`FTPrivacyRequestT` SET ExpiresAt=LEAST(ExpiresAt, DATE_SUB(cutover_utc, INTERVAL 1 SECOND))
        WHERE RespondedAt IS NULL AND ExpiresAt >= cutover_utc;
    UPDATE `wapps_production_v2`.`TNNARefreshTokenT` SET RevokedAt=cutover_utc WHERE RevokedAt IS NULL;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=4, AccessType='ADMIN_GRANT', StartDate='2026-09-15', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=1;
    INSERT INTO `wapps_production_v2`.`UserSubscriptionT`
        (UserID,PlanID,AccessType,StartDate,EndDate,Active,PromoCodeID,CreatedDate,ModifiedDate)
        VALUES (43,3,'ADMIN_GRANT','2026-11-19','2200-01-01',1,NULL,cutover_utc,cutover_utc);
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-09-20', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=44;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-09-21', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=49;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-09-22', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=51;
    INSERT INTO `wapps_production_v2`.`UserSubscriptionT`
        (UserID,PlanID,AccessType,StartDate,EndDate,Active,PromoCodeID,CreatedDate,ModifiedDate)
        VALUES (52,3,'ADMIN_GRANT','2026-11-19','2200-01-01',1,NULL,cutover_utc,cutover_utc);
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-09-26', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=53;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-09-29', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=54;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-10-02', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=56;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-10-04', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=57;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-10-10', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=58;
    UPDATE `wapps_production_v2`.`UserSubscriptionT`
        SET PlanID=3, AccessType='ADMIN_GRANT', StartDate='2026-11-02', EndDate='2200-01-01',
            Active=1, PromoCodeID=NULL, ModifiedDate=cutover_utc
        WHERE UserID=61;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`AdminTransferStateT`) = 1 AND EXISTS (SELECT 1 FROM `wapps_production_v2`.`AdminTransferStateT` WHERE ControlID = 1 AND `InitiatorUserID` IS NULL AND `InitiatorUserName` IS NULL AND `InitiatorSessionPublicID` IS NULL AND `TargetUserID` IS NULL AND `TargetUserName` IS NULL AND `TokenHash` IS NULL AND `CreatedAt` IS NULL AND `ExpiresAt` IS NULL AND `CompletedAt` IS NULL AND `CancelledAt` IS NULL)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Admin transfer initialization';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 1 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 1';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 40 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2030-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 40';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 42 AND `PlanID` <=> 3 AND `AccessType` <=> 'PROMO' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2026-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> 1) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 42';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 43 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL AND CreatedDate = cutover_utc AND ModifiedDate = cutover_utc) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 43';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 44 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-20' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 44';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 45 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-19' AND `EndDate` <=> '2026-10-19' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 45';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 48 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-16' AND `EndDate` <=> '2026-10-16' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 48';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 49 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-21' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 49';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 51 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-22' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 51';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 52 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL AND CreatedDate = cutover_utc AND ModifiedDate = cutover_utc) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 52';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 53 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-26' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 53';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 54 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 54';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 55 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2026-10-29' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 55';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 56 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 56';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 57 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-04' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 57';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 58 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-10' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 58';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT` WHERE UserID = 61 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 61';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`ActivitiesT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='ActivitiesT' WHERE x.`UserActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserActivityID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetCardT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetCardT' WHERE x.`UserCardID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserCardID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetDescriptionT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetDescriptionT' WHERE x.`UserDescriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserDescriptionID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetEstimateAllowanceT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetEstimateAllowanceT' WHERE x.`UserEstimateID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEstimateID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetInT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetInT' WHERE x.`UserInID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetLeaseRentT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLeaseRentT' WHERE x.`UserLeaseRentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLeaseRentID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetLoanT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLoanT' WHERE x.`UserLoanID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLoanID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetMyInvestmentT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyInvestmentT' WHERE x.`UserInvestmentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInvestmentID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetMyMoneyT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyMoneyT' WHERE x.`UserMoneyID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserMoneyID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetOutT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetOutT' WHERE x.`UserOutID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserOutID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetRecurrenceT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetRecurrenceT' WHERE x.`UserRecurrenceID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserRecurrenceID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`BudgetSubscriptionT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetSubscriptionT' WHERE x.`UserSubscriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserSubscriptionID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`InterestEarnedT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='InterestEarnedT' WHERE x.`UserIntErndID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserIntErndID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightsT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='WeightsT' WHERE x.`UserWeightID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserWeightID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='etfActivityT' WHERE x.`UserEtfActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEtfActivityID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightActivitiesT` x LEFT JOIN `wapps_production_v2`.`WeightsT` y ON x.`WeightID`=y.`WeightID` WHERE x.`WeightID` IS NOT NULL AND (y.`WeightID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: ownership WeightID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`WeightActivitiesT` x LEFT JOIN `wapps_production_v2`.`ActivitiesT` y ON x.`ActivityID`=y.`ActivityID` WHERE x.`ActivityID` IS NOT NULL AND (y.`ActivityID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: ownership ActivityID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: ownership etfCategoryID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfActivityT` x LEFT JOIN `wapps_production_v2`.`etfSymbolT` y ON x.`etfSymbolID`=y.`etfSymbolID` WHERE x.`etfSymbolID` IS NOT NULL AND (y.`etfSymbolID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: ownership etfSymbolID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wapps_production_v2`.`etfSymbolT` x LEFT JOIN `wapps_production_v2`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: ownership etfCategoryID';
    END IF;
    IF NOT COALESCE(((SELECT COUNT(*) FROM `wapps_production_v2`.`UserSubscriptionT`)=17 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSecurityT` WHERE SecurityVersion=1)=17 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE IsAdministrator=1 AND UserID=1)=1 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE IsAdministrator<>0)=1), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Final account/security mismatch';
    END IF;
    COMMIT;
    SELECT 'PASS_TRANSFORMATIONS' AS Result, cutover_utc AS CutoverUTC;
END//
DELIMITER ;
