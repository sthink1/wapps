-- P04 candidate migration
-- OFFLINE ONLY: MariaDB 12.3.4 on 127.0.0.1:3309; never run at HelioHost.
-- Do not use --force. Execute via the MariaDB CLI, not phpMyAdmin.
SET SESSION time_zone = '+00:00';
SET SESSION sql_mode = 'STRICT_ALL_TABLES,NO_AUTO_VALUE_ON_ZERO,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET SESSION group_concat_max_len = 1048576;
SET SESSION foreign_key_checks = 1;
SET NAMES utf8mb4;
DELIMITER //
BEGIN NOT ATOMIC
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    DECLARE EXIT HANDLER FOR SQLWARNING
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Migration SQL warning; stop';
    END;
    IF NOT (COALESCE((@@port = 3309 AND @@global.bind_address = '127.0.0.1' AND LOWER(@@datadir) LIKE '%wa_p04%' AND VERSION() LIKE '12.3.4-MariaDB%'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wrong isolated instance';
    END IF;
    START TRANSACTION;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_source' AND TABLE_TYPE = 'BASE TABLE' AND ENGINE = 'InnoDB') = 66 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_source') = 66 AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'wa_p04_source') = 620 AND (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'wa_p04_source') = 63),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'wa_p04_source: inventory mismatch';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_candidate' AND TABLE_TYPE = 'BASE TABLE' AND ENGINE = 'InnoDB') = 74 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_candidate') = 74 AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'wa_p04_candidate') = 668 AND (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'wa_p04_candidate') = 62),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'wa_p04_candidate: inventory mismatch';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT(UserID,':',UserName) ORDER BY UserID SEPARATOR '|'),256) FROM `wa_p04_source`.`UsersT`) = '4579f8d7c954218cc3d18ea9fcaf346b4b6896dba390b212cef7169436f7d204'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account identity drift: stop and reconcile';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT_WS(':',UserSubscriptionID,UserID,PlanID,AccessType,StartDate,COALESCE(CAST(EndDate AS CHAR),'~'),Active,COALESCE(CAST(PromoCodeID AS CHAR),'~')) ORDER BY UserSubscriptionID SEPARATOR '|'),256) FROM `wa_p04_source`.`UserSubscriptionT`) = 'dffb8238022a6660e453ad64b2aa9e091e151cdfc4bc9fa18097bfc529927551'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription drift: stop and reconcile';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`ActivitiesT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferAuditT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminTransferAuditT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferStateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminTransferStateT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AppT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetCardT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetDescriptionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetInT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLeaseRentT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLoanT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyInvestmentT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyMoneyT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetOutT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetSubscriptionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`ConsentTextVersionsT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ConsentTextVersionsT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfActivityT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfCategoryT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfSymbolT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FamilyTreeT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FamilyTreeT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactEmailVerificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventPersonT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeActivityT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeActivityT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreePersonT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeUserT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTImageT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTImageT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkVerificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNotificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNotificationT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTParentT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTParentT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPartnerT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPartnerT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonMergeT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonMergeT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonPrivacyT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPetT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPetT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyAttemptT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyRequestT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyUnlockT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTRecordArchiveT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTRecordArchiveT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTSiblingT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTSiblingT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTTreeMergeT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTTreeMergeT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`InterestEarnedT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginIpRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginIpRateT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginRateT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginVerificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationConsentHistoryT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationConsentHistoryT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationHistoryT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationHistoryT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationPreferencesT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationPreferencesT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationSuppressionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationSuppressionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetRateT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoCodeT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoCodeT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoRedemptionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`SubscriptionPlanT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`SystemSettingsT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNADeviceT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNARefreshTokenT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAUserT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAVersionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAVersionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TrackUsageT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserAgreementHistoryT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSecurityT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSecurityT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSequenceT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UsersT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserUsageT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WebRefreshTokenT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebRefreshTokenT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WebSessionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebSessionT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightActivitiesT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: candidate must be empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightsT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: candidate must be empty';
    END IF;
    SET @wa_p04_cutover = UTC_TIMESTAMP();
    SET @wa_p04_next_sub = GREATEST((SELECT COALESCE(MAX(UserSubscriptionID),0)+1 FROM `wa_p04_source`.`UserSubscriptionT`), (SELECT COALESCE(AUTO_INCREMENT,1) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_source' AND TABLE_NAME = 'UserSubscriptionT'));
    INSERT INTO `wa_p04_candidate`.`AdminTransferStateT` (ControlID) VALUES (1);
    -- ConsentTextVersionsT
    INSERT INTO `wa_p04_candidate`.`ConsentTextVersionsT` (
        `ConsentTextVersionID`,
        `ConsentType`,
        `VersionNumber`,
        `ConsentText`,
        `EffectiveDate`,
        `RetiredDate`,
        `IsActive`,
        `CreatedAt`
    )
    SELECT
        s.`ConsentTextVersionID`,
        s.`ConsentType`,
        s.`VersionNumber`,
        s.`ConsentText`,
        s.`EffectiveDate`,
        s.`RetiredDate`,
        s.`IsActive`,
        s.`CreatedAt`
    FROM `wa_p04_source`.`ConsentTextVersionsT` s;
    -- FTContactEmailVerificationT
    INSERT INTO `wa_p04_candidate`.`FTContactEmailVerificationT` (
        `VerificationID`,
        `ContactID`,
        `PersonID`,
        `EmailAddress`,
        `TokenHash`,
        `RequestedByUserID`,
        `RequestedAt`,
        `ExpiresAt`,
        `RespondedAt`,
        `Response`
    )
    SELECT
        s.`VerificationID`,
        s.`ContactID`,
        s.`PersonID`,
        s.`EmailAddress`,
        s.`TokenHash`,
        s.`RequestedByUserID`,
        s.`RequestedAt`,
        CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END,
        s.`RespondedAt`,
        s.`Response`
    FROM `wa_p04_source`.`FTContactEmailVerificationT` s;
    -- FTContactT
    INSERT INTO `wa_p04_candidate`.`FTContactT` (
        `ContactID`,
        `PersonID`,
        `ContactType`,
        `ContactValue`,
        `ContactNote`,
        `IsPrimary`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`ContactID`,
        s.`PersonID`,
        s.`ContactType`,
        s.`ContactValue`,
        s.`ContactNote`,
        s.`IsPrimary`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTContactT` s;
    -- FTEventPersonT
    INSERT INTO `wa_p04_candidate`.`FTEventPersonT` (
        `EventPersonID`,
        `EventID`,
        `PersonID`,
        `PersonRole`,
        `AddedByUserID`,
        `AddedAt`
    )
    SELECT
        s.`EventPersonID`,
        s.`EventID`,
        s.`PersonID`,
        s.`PersonRole`,
        s.`AddedByUserID`,
        s.`AddedAt`
    FROM `wa_p04_source`.`FTEventPersonT` s;
    -- FTEventT
    INSERT INTO `wa_p04_candidate`.`FTEventT` (
        `EventID`,
        `EventType`,
        `EventDate`,
        `EventPlace`,
        `EventDescription`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`,
        `AutoPersonID`,
        `AutoEventType`
    )
    SELECT
        s.`EventID`,
        s.`EventType`,
        s.`EventDate`,
        s.`EventPlace`,
        s.`EventDescription`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`,
        s.`AutoPersonID`,
        s.`AutoEventType`
    FROM `wa_p04_source`.`FTEventT` s;
    -- FTFamilyTreeActivityT
    INSERT INTO `wa_p04_candidate`.`FTFamilyTreeActivityT` (
        `ActivityID`,
        `FamilyTreeID`,
        `UserID`,
        `ActivityType`,
        `EntityType`,
        `EntityID`,
        `AffectedPersonID`,
        `TargetCreatedByUserID`,
        `ActivityAt`,
        `ActivityDescription`
    )
    SELECT
        s.`ActivityID`,
        s.`FamilyTreeID`,
        s.`UserID`,
        s.`ActivityType`,
        s.`EntityType`,
        s.`EntityID`,
        s.`AffectedPersonID`,
        s.`TargetCreatedByUserID`,
        s.`ActivityAt`,
        s.`ActivityDescription`
    FROM `wa_p04_source`.`FTFamilyTreeActivityT` s;
    -- FTFamilyTreePersonT
    INSERT INTO `wa_p04_candidate`.`FTFamilyTreePersonT` (
        `FamilyTreePersonID`,
        `FamilyTreeID`,
        `PersonID`,
        `OriginFamilyTreeID`,
        `AddedByUserID`,
        `AddedAt`,
        `Notes`
    )
    SELECT
        s.`FamilyTreePersonID`,
        s.`FamilyTreeID`,
        s.`PersonID`,
        s.`OriginFamilyTreeID`,
        s.`AddedByUserID`,
        s.`AddedAt`,
        s.`Notes`
    FROM `wa_p04_source`.`FTFamilyTreePersonT` s;
    -- FTFamilyTreeUserT
    INSERT INTO `wa_p04_candidate`.`FTFamilyTreeUserT` (
        `FamilyTreeUserID`,
        `FamilyTreeID`,
        `UserID`,
        `JoinedAt`,
        `LastActivityAt`,
        `IsActive`,
        `AddedByUserID`
    )
    SELECT
        s.`FamilyTreeUserID`,
        s.`FamilyTreeID`,
        s.`UserID`,
        s.`JoinedAt`,
        s.`LastActivityAt`,
        s.`IsActive`,
        s.`AddedByUserID`
    FROM `wa_p04_source`.`FTFamilyTreeUserT` s;
    -- FTImageT
    INSERT INTO `wa_p04_candidate`.`FTImageT` (
        `ImageID`,
        `PersonID`,
        `ImageType`,
        `ApproxAge`,
        `ImageDate`,
        `StorageKey`,
        `OriginalFileName`,
        `Caption`,
        `SortOrder`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`ImageID`,
        s.`PersonID`,
        s.`ImageType`,
        s.`ApproxAge`,
        s.`ImageDate`,
        s.`StorageKey`,
        s.`OriginalFileName`,
        s.`Caption`,
        s.`SortOrder`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTImageT` s;
    -- FTNetworkT
    INSERT INTO `wa_p04_candidate`.`FTNetworkT` (
        `NetworkID`,
        `PersonID`,
        `IncludeInSearch`,
        `NetworkNote`,
        `PreferredContactType`,
        `BusinessSeekingVendor`,
        `VendorSeekingBusiness`,
        `SeekingProfessionalServices`,
        `ProfessionalOfferingServices`,
        `CustomerSeekingBusiness`,
        `BusinessSeekingCustomers`,
        `PeopleNeedJobs`,
        `JobsNeedPeople`,
        `SeekingRelativesInArea`,
        `SeekingSchoolConnection`,
        `VerificationStatus`,
        `VerifiedEmail`,
        `VerificationRequestedAt`,
        `VerifiedAt`,
        `DeclinedAt`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`NetworkID`,
        s.`PersonID`,
        s.`IncludeInSearch`,
        s.`NetworkNote`,
        s.`PreferredContactType`,
        s.`BusinessSeekingVendor`,
        s.`VendorSeekingBusiness`,
        s.`SeekingProfessionalServices`,
        s.`ProfessionalOfferingServices`,
        s.`CustomerSeekingBusiness`,
        s.`BusinessSeekingCustomers`,
        s.`PeopleNeedJobs`,
        s.`JobsNeedPeople`,
        s.`SeekingRelativesInArea`,
        s.`SeekingSchoolConnection`,
        s.`VerificationStatus`,
        s.`VerifiedEmail`,
        s.`VerificationRequestedAt`,
        s.`VerifiedAt`,
        s.`DeclinedAt`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTNetworkT` s;
    -- FTNetworkVerificationT
    INSERT INTO `wa_p04_candidate`.`FTNetworkVerificationT` (
        `NetworkVerificationID`,
        `PersonID`,
        `FamilyTreeID`,
        `EmailAddress`,
        `TokenHash`,
        `RequestedByUserID`,
        `RequestedAt`,
        `ExpiresAt`,
        `RespondedAt`,
        `Response`
    )
    SELECT
        s.`NetworkVerificationID`,
        s.`PersonID`,
        s.`FamilyTreeID`,
        s.`EmailAddress`,
        s.`TokenHash`,
        s.`RequestedByUserID`,
        s.`RequestedAt`,
        CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END,
        s.`RespondedAt`,
        s.`Response`
    FROM `wa_p04_source`.`FTNetworkVerificationT` s;
    -- FTNotificationT
    INSERT INTO `wa_p04_candidate`.`FTNotificationT` (
        `NotificationID`,
        `FamilyTreeID`,
        `ActivityID`,
        `RecipientPersonID`,
        `RecipientUserID`,
        `ContactID`,
        `NotificationType`,
        `DeliveryMethod`,
        `NotificationText`,
        `Status`,
        `CreatedAt`,
        `SentAt`,
        `FailureReason`
    )
    SELECT
        s.`NotificationID`,
        s.`FamilyTreeID`,
        s.`ActivityID`,
        s.`RecipientPersonID`,
        s.`RecipientUserID`,
        s.`ContactID`,
        s.`NotificationType`,
        s.`DeliveryMethod`,
        s.`NotificationText`,
        s.`Status`,
        s.`CreatedAt`,
        s.`SentAt`,
        s.`FailureReason`
    FROM `wa_p04_source`.`FTNotificationT` s;
    -- FTParentT
    INSERT INTO `wa_p04_candidate`.`FTParentT` (
        `ParentRelationshipID`,
        `FamilyTreeID`,
        `PersonID`,
        `ParentPersonID`,
        `ParentType`,
        `AncestrySide`,
        `Notes`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`ParentRelationshipID`,
        s.`FamilyTreeID`,
        s.`PersonID`,
        s.`ParentPersonID`,
        s.`ParentType`,
        s.`AncestrySide`,
        s.`Notes`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTParentT` s;
    -- FTPartnerT
    INSERT INTO `wa_p04_candidate`.`FTPartnerT` (
        `PartnerRelationshipID`,
        `FamilyTreeID`,
        `PersonID`,
        `PartnerPersonID`,
        `RelationshipType`,
        `Notes`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`PartnerRelationshipID`,
        s.`FamilyTreeID`,
        s.`PersonID`,
        s.`PartnerPersonID`,
        s.`RelationshipType`,
        s.`Notes`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTPartnerT` s;
    -- FTPersonMergeT
    INSERT INTO `wa_p04_candidate`.`FTPersonMergeT` (
        `PersonMergeID`,
        `TreeMergeID`,
        `SourcePersonID`,
        `SurvivingPersonID`,
        `SourceFamilyTreeID`,
        `SurvivingFamilyTreeID`,
        `MergedByUserID`,
        `MergedAt`,
        `MergeReason`,
        `ConflictResolutionJSON`,
        `SourcePersonSnapshot`,
        `SurvivingPersonSnapshotBefore`,
        `SurvivingPersonSnapshotAfter`,
        `UndoByUserID`,
        `UndoAt`,
        `UndoReason`
    )
    SELECT
        s.`PersonMergeID`,
        s.`TreeMergeID`,
        s.`SourcePersonID`,
        s.`SurvivingPersonID`,
        s.`SourceFamilyTreeID`,
        s.`SurvivingFamilyTreeID`,
        s.`MergedByUserID`,
        s.`MergedAt`,
        s.`MergeReason`,
        s.`ConflictResolutionJSON`,
        s.`SourcePersonSnapshot`,
        s.`SurvivingPersonSnapshotBefore`,
        s.`SurvivingPersonSnapshotAfter`,
        s.`UndoByUserID`,
        s.`UndoAt`,
        s.`UndoReason`
    FROM `wa_p04_source`.`FTPersonMergeT` s;
    -- FTPersonPrivacyT
    INSERT INTO `wa_p04_candidate`.`FTPersonPrivacyT` (
        `PersonID`,
        `IsPrivate`,
        `KeyCode`,
        `VerifiedAt`,
        `UpdatedByUserID`
    )
    SELECT
        s.`PersonID`,
        s.`IsPrivate`,
        s.`KeyCode`,
        s.`VerifiedAt`,
        s.`UpdatedByUserID`
    FROM `wa_p04_source`.`FTPersonPrivacyT` s;
    -- FTPersonT
    INSERT INTO `wa_p04_candidate`.`FTPersonT` (
        `PersonID`,
        `FirstName`,
        `MiddleName`,
        `LastName`,
        `SuffixName`,
        `NickName`,
        `MaidenName`,
        `Gender`,
        `BirthDate`,
        `BirthPlace`,
        `CurrentCity`,
        `CurrentState`,
        `Died`,
        `DeathDate`,
        `DeathPlace`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`PersonID`,
        s.`FirstName`,
        s.`MiddleName`,
        s.`LastName`,
        s.`SuffixName`,
        s.`NickName`,
        s.`MaidenName`,
        s.`Gender`,
        s.`BirthDate`,
        s.`BirthPlace`,
        s.`CurrentCity`,
        s.`CurrentState`,
        s.`Died`,
        s.`DeathDate`,
        s.`DeathPlace`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTPersonT` s;
    -- FTPetT
    INSERT INTO `wa_p04_candidate`.`FTPetT` (
        `PetID`,
        `PersonID`,
        `PetName`,
        `BirthDate`,
        `Died`,
        `DeathDate`,
        `Comment`,
        `PictureStorageKey`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`PetID`,
        s.`PersonID`,
        s.`PetName`,
        s.`BirthDate`,
        s.`Died`,
        s.`DeathDate`,
        s.`Comment`,
        s.`PictureStorageKey`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTPetT` s;
    -- FTPrivacyAttemptT
    INSERT INTO `wa_p04_candidate`.`FTPrivacyAttemptT` (
        `AttemptID`,
        `PersonID`,
        `UserID`,
        `IsCorrect`,
        `AttemptedAt`
    )
    SELECT
        s.`AttemptID`,
        s.`PersonID`,
        s.`UserID`,
        s.`IsCorrect`,
        s.`AttemptedAt`
    FROM `wa_p04_source`.`FTPrivacyAttemptT` s;
    -- FTPrivacyRequestT
    INSERT INTO `wa_p04_candidate`.`FTPrivacyRequestT` (
        `RequestID`,
        `PersonID`,
        `FamilyTreeID`,
        `ContactID`,
        `EmailAddress`,
        `RequestedAction`,
        `ProposedKeyCode`,
        `TokenHash`,
        `RequestedByUserID`,
        `RequestedAt`,
        `ExpiresAt`,
        `RespondedAt`,
        `Response`
    )
    SELECT
        s.`RequestID`,
        s.`PersonID`,
        s.`FamilyTreeID`,
        s.`ContactID`,
        s.`EmailAddress`,
        s.`RequestedAction`,
        s.`ProposedKeyCode`,
        s.`TokenHash`,
        s.`RequestedByUserID`,
        s.`RequestedAt`,
        CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END,
        s.`RespondedAt`,
        s.`Response`
    FROM `wa_p04_source`.`FTPrivacyRequestT` s;
    -- FTRecordArchiveT
    INSERT INTO `wa_p04_candidate`.`FTRecordArchiveT` (
        `ArchiveID`,
        `FamilyTreeID`,
        `EntityType`,
        `EntityID`,
        `AffectedPersonID`,
        `OriginalCreatedByUserID`,
        `ChangedByUserID`,
        `ChangeType`,
        `BeforeData`,
        `AfterData`,
        `ArchivedAt`,
        `ExpiresAt`,
        `RestoredAt`,
        `RestoredByUserID`
    )
    SELECT
        s.`ArchiveID`,
        s.`FamilyTreeID`,
        s.`EntityType`,
        s.`EntityID`,
        s.`AffectedPersonID`,
        s.`OriginalCreatedByUserID`,
        s.`ChangedByUserID`,
        s.`ChangeType`,
        s.`BeforeData`,
        s.`AfterData`,
        s.`ArchivedAt`,
        s.`ExpiresAt`,
        s.`RestoredAt`,
        s.`RestoredByUserID`
    FROM `wa_p04_source`.`FTRecordArchiveT` s;
    -- FTTreeMergeT
    INSERT INTO `wa_p04_candidate`.`FTTreeMergeT` (
        `TreeMergeID`,
        `SourceFamilyTreeID`,
        `SurvivingFamilyTreeID`,
        `MergedByUserID`,
        `MergedAt`,
        `Status`,
        `BridgeJSON`,
        `DecisionsJSON`,
        `MergeSnapshot`,
        `CreatedR2KeysJSON`,
        `UndoneByUserID`,
        `UndoneAt`,
        `UndoNote`
    )
    SELECT
        s.`TreeMergeID`,
        s.`SourceFamilyTreeID`,
        s.`SurvivingFamilyTreeID`,
        s.`MergedByUserID`,
        s.`MergedAt`,
        s.`Status`,
        s.`BridgeJSON`,
        s.`DecisionsJSON`,
        s.`MergeSnapshot`,
        s.`CreatedR2KeysJSON`,
        s.`UndoneByUserID`,
        s.`UndoneAt`,
        s.`UndoNote`
    FROM `wa_p04_source`.`FTTreeMergeT` s;
    -- FamilyTreeT
    INSERT INTO `wa_p04_candidate`.`FamilyTreeT` (
        `FamilyTreeID`,
        `FamilyTreeCode`,
        `CreatedByUserID`,
        `CreatedAt`,
        `LastActivityAt`,
        `LastActivityByUserID`,
        `Status`,
        `MergedIntoFamilyTreeID`,
        `MergedAt`,
        `MergedByUserID`,
        `WarningSentAt`,
        `RetentionExtendedUntil`,
        `PendingDeletionAt`,
        `ScheduledDeletionAt`
    )
    SELECT
        s.`FamilyTreeID`,
        s.`FamilyTreeCode`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`LastActivityAt`,
        s.`LastActivityByUserID`,
        s.`Status`,
        s.`MergedIntoFamilyTreeID`,
        s.`MergedAt`,
        s.`MergedByUserID`,
        s.`WarningSentAt`,
        s.`RetentionExtendedUntil`,
        s.`PendingDeletionAt`,
        s.`ScheduledDeletionAt`
    FROM `wa_p04_source`.`FamilyTreeT` s;
    -- NotificationSuppressionT
    INSERT INTO `wa_p04_candidate`.`NotificationSuppressionT` (
        `NotificationSuppressionID`,
        `DestinationType`,
        `DestinationValue`,
        `DestinationKey`,
        `NotificationCategory`,
        `Channel`,
        `Reason`,
        `IsActive`,
        `CreatedAt`,
        `UpdatedAt`
    )
    SELECT
        s.`NotificationSuppressionID`,
        s.`DestinationType`,
        s.`DestinationValue`,
        s.`DestinationKey`,
        s.`NotificationCategory`,
        s.`Channel`,
        s.`Reason`,
        s.`IsActive`,
        s.`CreatedAt`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`NotificationSuppressionT` s;
    -- SubscriptionPlanT
    INSERT INTO `wa_p04_candidate`.`SubscriptionPlanT` (
        `PlanID`,
        `PlanName`,
        `PlanLevel`,
        `Active`
    )
    SELECT
        s.`PlanID`,
        s.`PlanName`,
        s.`PlanLevel`,
        s.`Active`
    FROM `wa_p04_source`.`SubscriptionPlanT` s;
    -- SystemSettingsT
    INSERT INTO `wa_p04_candidate`.`SystemSettingsT` (
        `SettingKey`,
        `SettingValue`,
        `Description`
    )
    SELECT
        s.`SettingKey`,
        s.`SettingValue`,
        s.`Description`
    FROM `wa_p04_source`.`SystemSettingsT` s;
    -- TNNAVersionT
    INSERT INTO `wa_p04_candidate`.`TNNAVersionT` (
        `TNNAVersionID`,
        `VersionCode`,
        `VersionName`,
        `MinimumSupportedVersionCode`,
        `DownloadUrl`,
        `ReleaseNotes`,
        `IsCurrent`,
        `ReleasedAt`
    )
    SELECT
        s.`TNNAVersionID`,
        s.`VersionCode`,
        s.`VersionName`,
        s.`MinimumSupportedVersionCode`,
        s.`DownloadUrl`,
        s.`ReleaseNotes`,
        s.`IsCurrent`,
        s.`ReleasedAt`
    FROM `wa_p04_source`.`TNNAVersionT` s;
    -- UsersT
    INSERT INTO `wa_p04_candidate`.`UsersT` (
        `UserID`,
        `UserName`,
        `PasswordHash`,
        `Email`,
        `Phone1`,
        `Phone2`,
        `TimeStamp`,
        `IsAdministrator`
    )
    SELECT
        s.`UserID`,
        s.`UserName`,
        s.`PasswordHash`,
        s.`Email`,
        s.`Phone1`,
        s.`Phone2`,
        s.`TimeStamp`,
        CASE WHEN s.UserID = 1 THEN 1 ELSE 0 END
    FROM `wa_p04_source`.`UsersT` s;
    -- ActivitiesT
    INSERT INTO `wa_p04_candidate`.`ActivitiesT` (
        `ActivityID`,
        `Activity`,
        `UserID`,
        `TimeStamp`,
        `UserActivityID`
    )
    SELECT
        s.`ActivityID`,
        s.`Activity`,
        s.`UserID`,
        s.`TimeStamp`,
        s.`UserActivityID`
    FROM `wa_p04_source`.`ActivitiesT` s;
    -- AppT
    INSERT INTO `wa_p04_candidate`.`AppT` (
        `AppID`,
        `AppKey`,
        `AppName`,
        `MinimumPlanID`,
        `CostCategory`,
        `Active`,
        `DevelopmentAvailable`
    )
    SELECT
        s.`AppID`,
        s.`AppKey`,
        s.`AppName`,
        s.`MinimumPlanID`,
        s.`CostCategory`,
        s.`Active`,
        s.`DevelopmentAvailable`
    FROM `wa_p04_source`.`AppT` s;
    -- BudgetCardT
    INSERT INTO `wa_p04_candidate`.`BudgetCardT` (
        `CardID`,
        `UserID`,
        `UserCardID`,
        `AccountName`,
        `Last4Digits`,
        `LastStatementDate`,
        `StatementBalance`,
        `PaymentDueDate`,
        `MinimumPaymentDue`,
        `MinimumPaymentDueChecked`,
        `MinimumPaymentAlternativeAmount`,
        `CreditLineTotal`,
        `CreditLineAvailable`,
        `Active`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`CardID`,
        s.`UserID`,
        s.`UserCardID`,
        s.`AccountName`,
        s.`Last4Digits`,
        s.`LastStatementDate`,
        s.`StatementBalance`,
        s.`PaymentDueDate`,
        s.`MinimumPaymentDue`,
        s.`MinimumPaymentDueChecked`,
        s.`MinimumPaymentAlternativeAmount`,
        s.`CreditLineTotal`,
        s.`CreditLineAvailable`,
        s.`Active`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetCardT` s;
    -- BudgetDescriptionT
    INSERT INTO `wa_p04_candidate`.`BudgetDescriptionT` (
        `DescriptionID`,
        `UserID`,
        `UserDescriptionID`,
        `InOrOut`,
        `Description`,
        `IsSystemDescription`,
        `Active`,
        `TimeStamp`
    )
    SELECT
        s.`DescriptionID`,
        s.`UserID`,
        s.`UserDescriptionID`,
        s.`InOrOut`,
        s.`Description`,
        s.`IsSystemDescription`,
        s.`Active`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetDescriptionT` s;
    -- BudgetMyInvestmentT
    INSERT INTO `wa_p04_candidate`.`BudgetMyInvestmentT` (
        `InvestmentID`,
        `UserID`,
        `UserInvestmentID`,
        `Account`,
        `BalanceCurrent`,
        `CreatedAt`,
        `UpdatedAt`
    )
    SELECT
        s.`InvestmentID`,
        s.`UserID`,
        s.`UserInvestmentID`,
        s.`Account`,
        s.`BalanceCurrent`,
        s.`CreatedAt`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`BudgetMyInvestmentT` s;
    -- BudgetMyMoneyT
    INSERT INTO `wa_p04_candidate`.`BudgetMyMoneyT` (
        `MoneyID`,
        `UserID`,
        `UserMoneyID`,
        `AccountPocket`,
        `BalanceCurrent`,
        `CreatedAt`,
        `UpdatedAt`
    )
    SELECT
        s.`MoneyID`,
        s.`UserID`,
        s.`UserMoneyID`,
        s.`AccountPocket`,
        s.`BalanceCurrent`,
        s.`CreatedAt`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`BudgetMyMoneyT` s;
    -- BudgetRecurrenceT
    INSERT INTO `wa_p04_candidate`.`BudgetRecurrenceT` (
        `RecurrenceID`,
        `UserID`,
        `UserRecurrenceID`,
        `FrequencyType`,
        `IntervalNumber`,
        `DailyPattern`,
        `MonthlyPattern`,
        `OrdinalPosition`,
        `OrdinalWeekday`,
        `YearlyPattern`,
        `YearMonth`,
        `YearDay`,
        `RangeType`,
        `OccurrenceCount`,
        `TimeStamp`
    )
    SELECT
        s.`RecurrenceID`,
        s.`UserID`,
        s.`UserRecurrenceID`,
        s.`FrequencyType`,
        s.`IntervalNumber`,
        s.`DailyPattern`,
        s.`MonthlyPattern`,
        s.`OrdinalPosition`,
        s.`OrdinalWeekday`,
        s.`YearlyPattern`,
        s.`YearMonth`,
        s.`YearDay`,
        s.`RangeType`,
        s.`OccurrenceCount`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetRecurrenceT` s;
    -- FTSiblingT
    INSERT INTO `wa_p04_candidate`.`FTSiblingT` (
        `SiblingRelationshipID`,
        `FamilyTreeID`,
        `PersonID`,
        `SiblingPersonID`,
        `Notes`,
        `CreatedByUserID`,
        `CreatedAt`,
        `UpdatedByUserID`,
        `UpdatedAt`
    )
    SELECT
        s.`SiblingRelationshipID`,
        s.`FamilyTreeID`,
        s.`PersonID`,
        s.`SiblingPersonID`,
        s.`Notes`,
        s.`CreatedByUserID`,
        s.`CreatedAt`,
        s.`UpdatedByUserID`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`FTSiblingT` s;
    -- InterestEarnedT
    INSERT INTO `wa_p04_candidate`.`InterestEarnedT` (
        `IntErndID`,
        `UserID`,
        `CompanyName`,
        `ContractNumber`,
        `DateOpened`,
        `Rate`,
        `UserIntErndID`,
        `Notes`
    )
    SELECT
        s.`IntErndID`,
        s.`UserID`,
        s.`CompanyName`,
        s.`ContractNumber`,
        s.`DateOpened`,
        s.`Rate`,
        s.`UserIntErndID`,
        s.`Notes`
    FROM `wa_p04_source`.`InterestEarnedT` s;
    -- NotificationConsentHistoryT
    INSERT INTO `wa_p04_candidate`.`NotificationConsentHistoryT` (
        `NotificationConsentHistoryID`,
        `UserID`,
        `EmailAddress`,
        `PhoneNumber`,
        `NotificationCategory`,
        `Channel`,
        `ConsentAction`,
        `ConsentTextVersionID`,
        `Source`,
        `CreatedAt`
    )
    SELECT
        s.`NotificationConsentHistoryID`,
        s.`UserID`,
        s.`EmailAddress`,
        s.`PhoneNumber`,
        s.`NotificationCategory`,
        s.`Channel`,
        s.`ConsentAction`,
        s.`ConsentTextVersionID`,
        s.`Source`,
        s.`CreatedAt`
    FROM `wa_p04_source`.`NotificationConsentHistoryT` s;
    -- NotificationHistoryT
    INSERT INTO `wa_p04_candidate`.`NotificationHistoryT` (
        `NotificationHistoryID`,
        `UserID`,
        `RecipientEmail`,
        `RecipientPhone`,
        `NotificationCategory`,
        `Channel`,
        `Subject`,
        `TemplateName`,
        `RelatedApp`,
        `RelatedRecordID`,
        `NotificationText`,
        `Status`,
        `UnsubscribeToken`,
        `CreatedAt`,
        `SentAt`,
        `FailureReason`
    )
    SELECT
        s.`NotificationHistoryID`,
        s.`UserID`,
        s.`RecipientEmail`,
        s.`RecipientPhone`,
        s.`NotificationCategory`,
        s.`Channel`,
        s.`Subject`,
        s.`TemplateName`,
        s.`RelatedApp`,
        s.`RelatedRecordID`,
        s.`NotificationText`,
        s.`Status`,
        s.`UnsubscribeToken`,
        s.`CreatedAt`,
        s.`SentAt`,
        s.`FailureReason`
    FROM `wa_p04_source`.`NotificationHistoryT` s;
    -- NotificationPreferencesT
    INSERT INTO `wa_p04_candidate`.`NotificationPreferencesT` (
        `NotificationPreferenceID`,
        `UserID`,
        `MarketingEmail`,
        `MarketingSMS`,
        `FamilyTreeEmail`,
        `AppNoticeEmail`,
        `CreatedAt`,
        `UpdatedAt`
    )
    SELECT
        s.`NotificationPreferenceID`,
        s.`UserID`,
        s.`MarketingEmail`,
        s.`MarketingSMS`,
        s.`FamilyTreeEmail`,
        s.`AppNoticeEmail`,
        s.`CreatedAt`,
        s.`UpdatedAt`
    FROM `wa_p04_source`.`NotificationPreferencesT` s;
    -- PromoCodeT
    INSERT INTO `wa_p04_candidate`.`PromoCodeT` (
        `PromoCodeID`,
        `Code`,
        `PlanID`,
        `StartDate`,
        `EndDate`,
        `Active`,
        `MaxUses`,
        `Uses`,
        `CreatedDate`
    )
    SELECT
        s.`PromoCodeID`,
        s.`Code`,
        s.`PlanID`,
        s.`StartDate`,
        s.`EndDate`,
        s.`Active`,
        s.`MaxUses`,
        s.`Uses`,
        s.`CreatedDate`
    FROM `wa_p04_source`.`PromoCodeT` s;
    -- TNNADeviceT
    INSERT INTO `wa_p04_candidate`.`TNNADeviceT` (
        `DeviceID`,
        `UserID`,
        `Platform`,
        `AppVersion`,
        `VersionCode`,
        `FirstSeenAt`,
        `LastSeenAt`
    )
    SELECT
        s.`DeviceID`,
        s.`UserID`,
        s.`Platform`,
        s.`AppVersion`,
        s.`VersionCode`,
        s.`FirstSeenAt`,
        s.`LastSeenAt`
    FROM `wa_p04_source`.`TNNADeviceT` s;
    -- TNNAUserT
    INSERT INTO `wa_p04_candidate`.`TNNAUserT` (
        `TNNAUserID`,
        `UserID`,
        `UpdateEmailOptIn`,
        `FirstRegisteredAt`,
        `LastSeenAt`
    )
    SELECT
        s.`TNNAUserID`,
        s.`UserID`,
        s.`UpdateEmailOptIn`,
        s.`FirstRegisteredAt`,
        s.`LastSeenAt`
    FROM `wa_p04_source`.`TNNAUserT` s;
    -- TrackUsageT
    INSERT INTO `wa_p04_candidate`.`TrackUsageT` (
        `ID`,
        `UserID`,
        `Page`,
        `Action`,
        `Duration`,
        `Timestamp`
    )
    SELECT
        s.`ID`,
        s.`UserID`,
        s.`Page`,
        s.`Action`,
        s.`Duration`,
        s.`Timestamp`
    FROM `wa_p04_source`.`TrackUsageT` s;
    -- UserAgreementHistoryT
    INSERT INTO `wa_p04_candidate`.`UserAgreementHistoryT` (
        `UserAgreementHistoryID`,
        `UserID`,
        `AgreementType`,
        `ConsentTextVersionID`,
        `AcceptedAt`
    )
    SELECT
        s.`UserAgreementHistoryID`,
        s.`UserID`,
        s.`AgreementType`,
        s.`ConsentTextVersionID`,
        s.`AcceptedAt`
    FROM `wa_p04_source`.`UserAgreementHistoryT` s;
    INSERT INTO `wa_p04_candidate`.`UserSecurityT` (UserID,SecurityVersion,UpdatedAt)
    SELECT UserID,1,@wa_p04_cutover FROM `wa_p04_source`.`UsersT`;
    -- UserSequenceT
    INSERT INTO `wa_p04_candidate`.`UserSequenceT` (
        `UserID`,
        `TableName`,
        `NextID`
    )
    SELECT
        s.`UserID`,
        s.`TableName`,
        s.`NextID`
    FROM `wa_p04_source`.`UserSequenceT` s;
    -- WeightsT
    INSERT INTO `wa_p04_candidate`.`WeightsT` (
        `WeightID`,
        `DateWeight`,
        `Weight`,
        `UserID`,
        `TimeStamp`,
        `UserWeightID`
    )
    SELECT
        s.`WeightID`,
        s.`DateWeight`,
        s.`Weight`,
        s.`UserID`,
        s.`TimeStamp`,
        s.`UserWeightID`
    FROM `wa_p04_source`.`WeightsT` s;
    -- etfCategoryT
    INSERT INTO `wa_p04_candidate`.`etfCategoryT` (
        `etfCategoryID`,
        `category`,
        `UserID`,
        `TimeStamp`
    )
    SELECT
        s.`etfCategoryID`,
        s.`category`,
        s.`UserID`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`etfCategoryT` s;
    -- BudgetEstimateAllowanceT
    INSERT INTO `wa_p04_candidate`.`BudgetEstimateAllowanceT` (
        `EstimateID`,
        `UserID`,
        `UserEstimateID`,
        `InOrOut`,
        `FromNameOrToName`,
        `Description`,
        `DateBegin`,
        `DateEnd`,
        `Amount`,
        `RecurrenceID`,
        `Active`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`EstimateID`,
        s.`UserID`,
        s.`UserEstimateID`,
        s.`InOrOut`,
        s.`FromNameOrToName`,
        s.`Description`,
        s.`DateBegin`,
        s.`DateEnd`,
        s.`Amount`,
        s.`RecurrenceID`,
        s.`Active`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetEstimateAllowanceT` s;
    -- BudgetInT
    INSERT INTO `wa_p04_candidate`.`BudgetInT` (
        `InID`,
        `UserID`,
        `UserInID`,
        `FromName`,
        `Description`,
        `DateBegin`,
        `DateEnd`,
        `Amount`,
        `RecurrenceID`,
        `Active`,
        `Estimated`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`InID`,
        s.`UserID`,
        s.`UserInID`,
        s.`FromName`,
        s.`Description`,
        s.`DateBegin`,
        s.`DateEnd`,
        s.`Amount`,
        s.`RecurrenceID`,
        s.`Active`,
        s.`Estimated`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetInT` s;
    -- BudgetLeaseRentT
    INSERT INTO `wa_p04_candidate`.`BudgetLeaseRentT` (
        `LeaseRentID`,
        `UserID`,
        `UserLeaseRentID`,
        `ToName`,
        `AgreementDate`,
        `Description`,
        `PaymentDateBegin`,
        `PaymentDateEnd`,
        `PaymentAmount`,
        `PaymentAmountIsEstimated`,
        `RecurrenceID`,
        `Active`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`LeaseRentID`,
        s.`UserID`,
        s.`UserLeaseRentID`,
        s.`ToName`,
        s.`AgreementDate`,
        s.`Description`,
        s.`PaymentDateBegin`,
        s.`PaymentDateEnd`,
        s.`PaymentAmount`,
        s.`PaymentAmountIsEstimated`,
        s.`RecurrenceID`,
        s.`Active`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetLeaseRentT` s;
    -- BudgetLoanT
    INSERT INTO `wa_p04_candidate`.`BudgetLoanT` (
        `LoanID`,
        `UserID`,
        `UserLoanID`,
        `FromName`,
        `DateLoan`,
        `Description`,
        `LoanAmount`,
        `LoanAmountIsEstimated`,
        `PaymentDateBegin`,
        `PaymentDateEnd`,
        `PaymentAmount`,
        `PaymentAmountIsEstimated`,
        `RecurrenceID`,
        `Active`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`LoanID`,
        s.`UserID`,
        s.`UserLoanID`,
        s.`FromName`,
        s.`DateLoan`,
        s.`Description`,
        s.`LoanAmount`,
        s.`LoanAmountIsEstimated`,
        s.`PaymentDateBegin`,
        s.`PaymentDateEnd`,
        s.`PaymentAmount`,
        s.`PaymentAmountIsEstimated`,
        s.`RecurrenceID`,
        s.`Active`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetLoanT` s;
    -- BudgetOutT
    INSERT INTO `wa_p04_candidate`.`BudgetOutT` (
        `OutID`,
        `UserID`,
        `UserOutID`,
        `ToName`,
        `Description`,
        `DateBegin`,
        `DateEnd`,
        `Amount`,
        `RecurrenceID`,
        `Active`,
        `Estimated`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`OutID`,
        s.`UserID`,
        s.`UserOutID`,
        s.`ToName`,
        s.`Description`,
        s.`DateBegin`,
        s.`DateEnd`,
        s.`Amount`,
        s.`RecurrenceID`,
        s.`Active`,
        s.`Estimated`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetOutT` s;
    -- BudgetRecurrenceMonthlyDayT
    INSERT INTO `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT` (
        `RecurrenceMonthlyDayID`,
        `RecurrenceID`,
        `DayOfMonth`,
        `IsLastDay`
    )
    SELECT
        s.`RecurrenceMonthlyDayID`,
        s.`RecurrenceID`,
        s.`DayOfMonth`,
        s.`IsLastDay`
    FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT` s;
    -- BudgetRecurrenceWeeklyDayT
    INSERT INTO `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT` (
        `RecurrenceWeeklyDayID`,
        `RecurrenceID`,
        `DayOfWeek`
    )
    SELECT
        s.`RecurrenceWeeklyDayID`,
        s.`RecurrenceID`,
        s.`DayOfWeek`
    FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT` s;
    -- BudgetSubscriptionT
    INSERT INTO `wa_p04_candidate`.`BudgetSubscriptionT` (
        `SubscriptionID`,
        `UserID`,
        `UserSubscriptionID`,
        `ToName`,
        `Description`,
        `Amount`,
        `DateBegin`,
        `DateEnd`,
        `PaymentAccount`,
        `RecurrenceID`,
        `AutoRenew`,
        `Active`,
        `Estimated`,
        `Note`,
        `TimeStamp`
    )
    SELECT
        s.`SubscriptionID`,
        s.`UserID`,
        s.`UserSubscriptionID`,
        s.`ToName`,
        s.`Description`,
        s.`Amount`,
        s.`DateBegin`,
        s.`DateEnd`,
        s.`PaymentAccount`,
        s.`RecurrenceID`,
        s.`AutoRenew`,
        s.`Active`,
        s.`Estimated`,
        s.`Note`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`BudgetSubscriptionT` s;
    -- PromoRedemptionT
    INSERT INTO `wa_p04_candidate`.`PromoRedemptionT` (
        `PromoRedemptionID`,
        `PromoCodeID`,
        `UserID`,
        `RedeemedDate`
    )
    SELECT
        s.`PromoRedemptionID`,
        s.`PromoCodeID`,
        s.`UserID`,
        s.`RedeemedDate`
    FROM `wa_p04_source`.`PromoRedemptionT` s;
    -- TNNARefreshTokenT
    INSERT INTO `wa_p04_candidate`.`TNNARefreshTokenT` (
        `RefreshTokenID`,
        `UserID`,
        `DeviceID`,
        `TokenHash`,
        `ExpiresAt`,
        `CreatedAt`,
        `LastUsedAt`,
        `RevokedAt`
    )
    SELECT
        s.`RefreshTokenID`,
        s.`UserID`,
        s.`DeviceID`,
        s.`TokenHash`,
        s.`ExpiresAt`,
        s.`CreatedAt`,
        s.`LastUsedAt`,
        COALESCE(s.RevokedAt,@wa_p04_cutover)
    FROM `wa_p04_source`.`TNNARefreshTokenT` s;
    -- UserSubscriptionT
    INSERT INTO `wa_p04_candidate`.`UserSubscriptionT` (
        `UserSubscriptionID`,
        `UserID`,
        `PlanID`,
        `AccessType`,
        `StartDate`,
        `EndDate`,
        `Active`,
        `PromoCodeID`,
        `CreatedDate`,
        `ModifiedDate`
    )
    SELECT
        s.`UserSubscriptionID`,
        s.`UserID`,
        CASE s.UserID WHEN 1 THEN 4 WHEN 44 THEN 3 WHEN 49 THEN 3 WHEN 51 THEN 3 WHEN 53 THEN 3 WHEN 54 THEN 3 WHEN 56 THEN 3 WHEN 57 THEN 3 WHEN 58 THEN 3 WHEN 61 THEN 3 ELSE s.`PlanID` END,
        CASE s.UserID WHEN 1 THEN 'ADMIN_GRANT' WHEN 44 THEN 'ADMIN_GRANT' WHEN 49 THEN 'ADMIN_GRANT' WHEN 51 THEN 'ADMIN_GRANT' WHEN 53 THEN 'ADMIN_GRANT' WHEN 54 THEN 'ADMIN_GRANT' WHEN 56 THEN 'ADMIN_GRANT' WHEN 57 THEN 'ADMIN_GRANT' WHEN 58 THEN 'ADMIN_GRANT' WHEN 61 THEN 'ADMIN_GRANT' ELSE s.`AccessType` END,
        CASE s.UserID WHEN 1 THEN '2026-09-15' WHEN 44 THEN '2026-09-20' WHEN 49 THEN '2026-09-21' WHEN 51 THEN '2026-09-22' WHEN 53 THEN '2026-09-26' WHEN 54 THEN '2026-09-29' WHEN 56 THEN '2026-10-02' WHEN 57 THEN '2026-10-04' WHEN 58 THEN '2026-10-10' WHEN 61 THEN '2026-11-02' ELSE s.`StartDate` END,
        CASE s.UserID WHEN 1 THEN '2200-01-01' WHEN 44 THEN '2200-01-01' WHEN 49 THEN '2200-01-01' WHEN 51 THEN '2200-01-01' WHEN 53 THEN '2200-01-01' WHEN 54 THEN '2200-01-01' WHEN 56 THEN '2200-01-01' WHEN 57 THEN '2200-01-01' WHEN 58 THEN '2200-01-01' WHEN 61 THEN '2200-01-01' ELSE s.`EndDate` END,
        CASE s.UserID WHEN 1 THEN 1 WHEN 44 THEN 1 WHEN 49 THEN 1 WHEN 51 THEN 1 WHEN 53 THEN 1 WHEN 54 THEN 1 WHEN 56 THEN 1 WHEN 57 THEN 1 WHEN 58 THEN 1 WHEN 61 THEN 1 ELSE s.`Active` END,
        CASE s.UserID WHEN 1 THEN NULL WHEN 44 THEN NULL WHEN 49 THEN NULL WHEN 51 THEN NULL WHEN 53 THEN NULL WHEN 54 THEN NULL WHEN 56 THEN NULL WHEN 57 THEN NULL WHEN 58 THEN NULL WHEN 61 THEN NULL ELSE s.`PromoCodeID` END,
        s.`CreatedDate`,
        CASE WHEN s.UserID IN (1,44,49,51,53,54,56,57,58,61) THEN @wa_p04_cutover ELSE s.ModifiedDate END
    FROM `wa_p04_source`.`UserSubscriptionT` s;
    INSERT INTO `wa_p04_candidate`.`UserSubscriptionT` (UserSubscriptionID,UserID,PlanID,AccessType,StartDate,EndDate,Active,PromoCodeID,CreatedDate,ModifiedDate)
    VALUES (@wa_p04_next_sub+0,43,3,'ADMIN_GRANT','2026-11-19','2200-01-01',1,NULL,@wa_p04_cutover,@wa_p04_cutover);
    INSERT INTO `wa_p04_candidate`.`UserSubscriptionT` (UserSubscriptionID,UserID,PlanID,AccessType,StartDate,EndDate,Active,PromoCodeID,CreatedDate,ModifiedDate)
    VALUES (@wa_p04_next_sub+1,52,3,'ADMIN_GRANT','2026-11-19','2200-01-01',1,NULL,@wa_p04_cutover,@wa_p04_cutover);
    -- UserUsageT
    INSERT INTO `wa_p04_candidate`.`UserUsageT` (
        `UsageID`,
        `UserID`,
        `AppID`,
        `EventType`,
        `Quantity`,
        `Detail`,
        `OccurredAt`
    )
    SELECT
        s.`UsageID`,
        s.`UserID`,
        s.`AppID`,
        s.`EventType`,
        s.`Quantity`,
        s.`Detail`,
        s.`OccurredAt`
    FROM `wa_p04_source`.`UserUsageT` s;
    -- WeightActivitiesT
    INSERT INTO `wa_p04_candidate`.`WeightActivitiesT` (
        `WeightActivityID`,
        `WeightID`,
        `ActivityID`,
        `UserID`,
        `TimeStamp`
    )
    SELECT
        s.`WeightActivityID`,
        s.`WeightID`,
        s.`ActivityID`,
        s.`UserID`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`WeightActivitiesT` s;
    -- etfSymbolT
    INSERT INTO `wa_p04_candidate`.`etfSymbolT` (
        `etfSymbolID`,
        `symbol`,
        `name`,
        `etfCategoryID`,
        `UserID`,
        `TimeStamp`,
        `listDate`
    )
    SELECT
        s.`etfSymbolID`,
        s.`symbol`,
        s.`name`,
        s.`etfCategoryID`,
        s.`UserID`,
        s.`TimeStamp`,
        s.`listDate`
    FROM `wa_p04_source`.`etfSymbolT` s;
    -- etfActivityT
    INSERT INTO `wa_p04_candidate`.`etfActivityT` (
        `etfActivityID`,
        `UserEtfActivityID`,
        `UserID`,
        `etfCategoryID`,
        `etfSymbolID`,
        `TransactionType`,
        `TransactionDate`,
        `Shares`,
        `PurchaseCost`,
        `SalePrice`,
        `TimeStamp`
    )
    SELECT
        s.`etfActivityID`,
        s.`UserEtfActivityID`,
        s.`UserID`,
        s.`etfCategoryID`,
        s.`etfSymbolID`,
        s.`TransactionType`,
        s.`TransactionDate`,
        s.`Shares`,
        s.`PurchaseCost`,
        s.`SalePrice`,
        s.`TimeStamp`
    FROM `wa_p04_source`.`etfActivityT` s;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`ConsentTextVersionsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ConsentTextVersionsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ConsentTextVersionsT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ConsentTextVersionsT` s LEFT JOIN `wa_p04_candidate`.`ConsentTextVersionsT` c ON c.`ConsentTextVersionID` = s.`ConsentTextVersionID`
        WHERE c.`ConsentTextVersionID` IS NULL OR NOT ((BINARY c.`ConsentTextVersionID` <=> BINARY (s.`ConsentTextVersionID`)) AND
                   (BINARY c.`ConsentType` <=> BINARY (s.`ConsentType`)) AND
                   (BINARY c.`VersionNumber` <=> BINARY (s.`VersionNumber`)) AND
                   (BINARY c.`ConsentText` <=> BINARY (s.`ConsentText`)) AND
                   (BINARY c.`EffectiveDate` <=> BINARY (s.`EffectiveDate`)) AND
                   (BINARY c.`RetiredDate` <=> BINARY (s.`RetiredDate`)) AND
                   (BINARY c.`IsActive` <=> BINARY (s.`IsActive`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ConsentTextVersionsT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactEmailVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactEmailVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactEmailVerificationT` s LEFT JOIN `wa_p04_candidate`.`FTContactEmailVerificationT` c ON c.`VerificationID` = s.`VerificationID`
        WHERE c.`VerificationID` IS NULL OR NOT ((BINARY c.`VerificationID` <=> BINARY (s.`VerificationID`)) AND
                   (BINARY c.`ContactID` <=> BINARY (s.`ContactID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`RequestedByUserID` <=> BINARY (s.`RequestedByUserID`)) AND
                   (BINARY c.`RequestedAt` <=> BINARY (s.`RequestedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTContactT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactT` s LEFT JOIN `wa_p04_candidate`.`FTContactT` c ON c.`ContactID` = s.`ContactID`
        WHERE c.`ContactID` IS NULL OR NOT ((BINARY c.`ContactID` <=> BINARY (s.`ContactID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`ContactType` <=> BINARY (s.`ContactType`)) AND
                   (BINARY c.`ContactValue` <=> BINARY (s.`ContactValue`)) AND
                   (BINARY c.`ContactNote` <=> BINARY (s.`ContactNote`)) AND
                   (BINARY c.`IsPrimary` <=> BINARY (s.`IsPrimary`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventPersonT` s LEFT JOIN `wa_p04_candidate`.`FTEventPersonT` c ON c.`EventPersonID` = s.`EventPersonID`
        WHERE c.`EventPersonID` IS NULL OR NOT ((BINARY c.`EventPersonID` <=> BINARY (s.`EventPersonID`)) AND
                   (BINARY c.`EventID` <=> BINARY (s.`EventID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`PersonRole` <=> BINARY (s.`PersonRole`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTEventT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventT` s LEFT JOIN `wa_p04_candidate`.`FTEventT` c ON c.`EventID` = s.`EventID`
        WHERE c.`EventID` IS NULL OR NOT ((BINARY c.`EventID` <=> BINARY (s.`EventID`)) AND
                   (BINARY c.`EventType` <=> BINARY (s.`EventType`)) AND
                   (BINARY c.`EventDate` <=> BINARY (s.`EventDate`)) AND
                   (BINARY c.`EventPlace` <=> BINARY (s.`EventPlace`)) AND
                   (BINARY c.`EventDescription` <=> BINARY (s.`EventDescription`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`)) AND
                   (BINARY c.`AutoPersonID` <=> BINARY (s.`AutoPersonID`)) AND
                   (BINARY c.`AutoEventType` <=> BINARY (s.`AutoEventType`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeActivityT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeActivityT` s LEFT JOIN `wa_p04_candidate`.`FTFamilyTreeActivityT` c ON c.`ActivityID` = s.`ActivityID`
        WHERE c.`ActivityID` IS NULL OR NOT ((BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`ActivityType` <=> BINARY (s.`ActivityType`)) AND
                   (BINARY c.`EntityType` <=> BINARY (s.`EntityType`)) AND
                   (BINARY c.`EntityID` <=> BINARY (s.`EntityID`)) AND
                   (BINARY c.`AffectedPersonID` <=> BINARY (s.`AffectedPersonID`)) AND
                   (BINARY c.`TargetCreatedByUserID` <=> BINARY (s.`TargetCreatedByUserID`)) AND
                   (BINARY c.`ActivityAt` <=> BINARY (s.`ActivityAt`)) AND
                   (BINARY c.`ActivityDescription` <=> BINARY (s.`ActivityDescription`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeActivityT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreePersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreePersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreePersonT` s LEFT JOIN `wa_p04_candidate`.`FTFamilyTreePersonT` c ON c.`FamilyTreePersonID` = s.`FamilyTreePersonID`
        WHERE c.`FamilyTreePersonID` IS NULL OR NOT ((BINARY c.`FamilyTreePersonID` <=> BINARY (s.`FamilyTreePersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`OriginFamilyTreeID` <=> BINARY (s.`OriginFamilyTreeID`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTFamilyTreeUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeUserT` s LEFT JOIN `wa_p04_candidate`.`FTFamilyTreeUserT` c ON c.`FamilyTreeUserID` = s.`FamilyTreeUserID`
        WHERE c.`FamilyTreeUserID` IS NULL OR NOT ((BINARY c.`FamilyTreeUserID` <=> BINARY (s.`FamilyTreeUserID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`JoinedAt` <=> BINARY (s.`JoinedAt`)) AND
                   (BINARY c.`LastActivityAt` <=> BINARY (s.`LastActivityAt`)) AND
                   (BINARY c.`IsActive` <=> BINARY (s.`IsActive`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTImageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTImageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTImageT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTImageT` s LEFT JOIN `wa_p04_candidate`.`FTImageT` c ON c.`ImageID` = s.`ImageID`
        WHERE c.`ImageID` IS NULL OR NOT ((BINARY c.`ImageID` <=> BINARY (s.`ImageID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`ImageType` <=> BINARY (s.`ImageType`)) AND
                   (BINARY c.`ApproxAge` <=> BINARY (s.`ApproxAge`)) AND
                   (BINARY c.`ImageDate` <=> BINARY (s.`ImageDate`)) AND
                   (BINARY c.`StorageKey` <=> BINARY (s.`StorageKey`)) AND
                   (BINARY c.`OriginalFileName` <=> BINARY (s.`OriginalFileName`)) AND
                   (BINARY c.`Caption` <=> BINARY (s.`Caption`)) AND
                   (BINARY c.`SortOrder` <=> BINARY (s.`SortOrder`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTImageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkT` s LEFT JOIN `wa_p04_candidate`.`FTNetworkT` c ON c.`NetworkID` = s.`NetworkID`
        WHERE c.`NetworkID` IS NULL OR NOT ((BINARY c.`NetworkID` <=> BINARY (s.`NetworkID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`IncludeInSearch` <=> BINARY (s.`IncludeInSearch`)) AND
                   (BINARY c.`NetworkNote` <=> BINARY (s.`NetworkNote`)) AND
                   (BINARY c.`PreferredContactType` <=> BINARY (s.`PreferredContactType`)) AND
                   (BINARY c.`BusinessSeekingVendor` <=> BINARY (s.`BusinessSeekingVendor`)) AND
                   (BINARY c.`VendorSeekingBusiness` <=> BINARY (s.`VendorSeekingBusiness`)) AND
                   (BINARY c.`SeekingProfessionalServices` <=> BINARY (s.`SeekingProfessionalServices`)) AND
                   (BINARY c.`ProfessionalOfferingServices` <=> BINARY (s.`ProfessionalOfferingServices`)) AND
                   (BINARY c.`CustomerSeekingBusiness` <=> BINARY (s.`CustomerSeekingBusiness`)) AND
                   (BINARY c.`BusinessSeekingCustomers` <=> BINARY (s.`BusinessSeekingCustomers`)) AND
                   (BINARY c.`PeopleNeedJobs` <=> BINARY (s.`PeopleNeedJobs`)) AND
                   (BINARY c.`JobsNeedPeople` <=> BINARY (s.`JobsNeedPeople`)) AND
                   (BINARY c.`SeekingRelativesInArea` <=> BINARY (s.`SeekingRelativesInArea`)) AND
                   (BINARY c.`SeekingSchoolConnection` <=> BINARY (s.`SeekingSchoolConnection`)) AND
                   (BINARY c.`VerificationStatus` <=> BINARY (s.`VerificationStatus`)) AND
                   (BINARY c.`VerifiedEmail` <=> BINARY (s.`VerifiedEmail`)) AND
                   (BINARY c.`VerificationRequestedAt` <=> BINARY (s.`VerificationRequestedAt`)) AND
                   (BINARY c.`VerifiedAt` <=> BINARY (s.`VerifiedAt`)) AND
                   (BINARY c.`DeclinedAt` <=> BINARY (s.`DeclinedAt`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNetworkVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkVerificationT` s LEFT JOIN `wa_p04_candidate`.`FTNetworkVerificationT` c ON c.`NetworkVerificationID` = s.`NetworkVerificationID`
        WHERE c.`NetworkVerificationID` IS NULL OR NOT ((BINARY c.`NetworkVerificationID` <=> BINARY (s.`NetworkVerificationID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`RequestedByUserID` <=> BINARY (s.`RequestedByUserID`)) AND
                   (BINARY c.`RequestedAt` <=> BINARY (s.`RequestedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTNotificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNotificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNotificationT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNotificationT` s LEFT JOIN `wa_p04_candidate`.`FTNotificationT` c ON c.`NotificationID` = s.`NotificationID`
        WHERE c.`NotificationID` IS NULL OR NOT ((BINARY c.`NotificationID` <=> BINARY (s.`NotificationID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`RecipientPersonID` <=> BINARY (s.`RecipientPersonID`)) AND
                   (BINARY c.`RecipientUserID` <=> BINARY (s.`RecipientUserID`)) AND
                   (BINARY c.`ContactID` <=> BINARY (s.`ContactID`)) AND
                   (BINARY c.`NotificationType` <=> BINARY (s.`NotificationType`)) AND
                   (BINARY c.`DeliveryMethod` <=> BINARY (s.`DeliveryMethod`)) AND
                   (BINARY c.`NotificationText` <=> BINARY (s.`NotificationText`)) AND
                   (BINARY c.`Status` <=> BINARY (s.`Status`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`SentAt` <=> BINARY (s.`SentAt`)) AND
                   (BINARY c.`FailureReason` <=> BINARY (s.`FailureReason`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNotificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTParentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTParentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTParentT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTParentT` s LEFT JOIN `wa_p04_candidate`.`FTParentT` c ON c.`ParentRelationshipID` = s.`ParentRelationshipID`
        WHERE c.`ParentRelationshipID` IS NULL OR NOT ((BINARY c.`ParentRelationshipID` <=> BINARY (s.`ParentRelationshipID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`ParentPersonID` <=> BINARY (s.`ParentPersonID`)) AND
                   (BINARY c.`ParentType` <=> BINARY (s.`ParentType`)) AND
                   (BINARY c.`AncestrySide` <=> BINARY (s.`AncestrySide`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTParentT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPartnerT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPartnerT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPartnerT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPartnerT` s LEFT JOIN `wa_p04_candidate`.`FTPartnerT` c ON c.`PartnerRelationshipID` = s.`PartnerRelationshipID`
        WHERE c.`PartnerRelationshipID` IS NULL OR NOT ((BINARY c.`PartnerRelationshipID` <=> BINARY (s.`PartnerRelationshipID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`PartnerPersonID` <=> BINARY (s.`PartnerPersonID`)) AND
                   (BINARY c.`RelationshipType` <=> BINARY (s.`RelationshipType`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPartnerT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonMergeT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonMergeT` s LEFT JOIN `wa_p04_candidate`.`FTPersonMergeT` c ON c.`PersonMergeID` = s.`PersonMergeID`
        WHERE c.`PersonMergeID` IS NULL OR NOT ((BINARY c.`PersonMergeID` <=> BINARY (s.`PersonMergeID`)) AND
                   (BINARY c.`TreeMergeID` <=> BINARY (s.`TreeMergeID`)) AND
                   (BINARY c.`SourcePersonID` <=> BINARY (s.`SourcePersonID`)) AND
                   (BINARY c.`SurvivingPersonID` <=> BINARY (s.`SurvivingPersonID`)) AND
                   (BINARY c.`SourceFamilyTreeID` <=> BINARY (s.`SourceFamilyTreeID`)) AND
                   (BINARY c.`SurvivingFamilyTreeID` <=> BINARY (s.`SurvivingFamilyTreeID`)) AND
                   (BINARY c.`MergedByUserID` <=> BINARY (s.`MergedByUserID`)) AND
                   (BINARY c.`MergedAt` <=> BINARY (s.`MergedAt`)) AND
                   (BINARY c.`MergeReason` <=> BINARY (s.`MergeReason`)) AND
                   (BINARY c.`ConflictResolutionJSON` <=> BINARY (s.`ConflictResolutionJSON`)) AND
                   (BINARY c.`SourcePersonSnapshot` <=> BINARY (s.`SourcePersonSnapshot`)) AND
                   (BINARY c.`SurvivingPersonSnapshotBefore` <=> BINARY (s.`SurvivingPersonSnapshotBefore`)) AND
                   (BINARY c.`SurvivingPersonSnapshotAfter` <=> BINARY (s.`SurvivingPersonSnapshotAfter`)) AND
                   (BINARY c.`UndoByUserID` <=> BINARY (s.`UndoByUserID`)) AND
                   (BINARY c.`UndoAt` <=> BINARY (s.`UndoAt`)) AND
                   (BINARY c.`UndoReason` <=> BINARY (s.`UndoReason`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonMergeT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonPrivacyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonPrivacyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonPrivacyT` s LEFT JOIN `wa_p04_candidate`.`FTPersonPrivacyT` c ON c.`PersonID` = s.`PersonID`
        WHERE c.`PersonID` IS NULL OR NOT ((BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`IsPrivate` <=> BINARY (s.`IsPrivate`)) AND
                   (BINARY c.`KeyCode` <=> BINARY (s.`KeyCode`)) AND
                   (BINARY c.`VerifiedAt` <=> BINARY (s.`VerifiedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonT` s LEFT JOIN `wa_p04_candidate`.`FTPersonT` c ON c.`PersonID` = s.`PersonID`
        WHERE c.`PersonID` IS NULL OR NOT ((BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`FirstName` <=> BINARY (s.`FirstName`)) AND
                   (BINARY c.`MiddleName` <=> BINARY (s.`MiddleName`)) AND
                   (BINARY c.`LastName` <=> BINARY (s.`LastName`)) AND
                   (BINARY c.`SuffixName` <=> BINARY (s.`SuffixName`)) AND
                   (BINARY c.`NickName` <=> BINARY (s.`NickName`)) AND
                   (BINARY c.`MaidenName` <=> BINARY (s.`MaidenName`)) AND
                   (BINARY c.`Gender` <=> BINARY (s.`Gender`)) AND
                   (BINARY c.`BirthDate` <=> BINARY (s.`BirthDate`)) AND
                   (BINARY c.`BirthPlace` <=> BINARY (s.`BirthPlace`)) AND
                   (BINARY c.`CurrentCity` <=> BINARY (s.`CurrentCity`)) AND
                   (BINARY c.`CurrentState` <=> BINARY (s.`CurrentState`)) AND
                   (BINARY c.`Died` <=> BINARY (s.`Died`)) AND
                   (BINARY c.`DeathDate` <=> BINARY (s.`DeathDate`)) AND
                   (BINARY c.`DeathPlace` <=> BINARY (s.`DeathPlace`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPetT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPetT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPetT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPetT` s LEFT JOIN `wa_p04_candidate`.`FTPetT` c ON c.`PetID` = s.`PetID`
        WHERE c.`PetID` IS NULL OR NOT ((BINARY c.`PetID` <=> BINARY (s.`PetID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`PetName` <=> BINARY (s.`PetName`)) AND
                   (BINARY c.`BirthDate` <=> BINARY (s.`BirthDate`)) AND
                   (BINARY c.`Died` <=> BINARY (s.`Died`)) AND
                   (BINARY c.`DeathDate` <=> BINARY (s.`DeathDate`)) AND
                   (BINARY c.`Comment` <=> BINARY (s.`Comment`)) AND
                   (BINARY c.`PictureStorageKey` <=> BINARY (s.`PictureStorageKey`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPetT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyAttemptT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyAttemptT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyAttemptT` s LEFT JOIN `wa_p04_candidate`.`FTPrivacyAttemptT` c ON c.`AttemptID` = s.`AttemptID`
        WHERE c.`AttemptID` IS NULL OR NOT ((BINARY c.`AttemptID` <=> BINARY (s.`AttemptID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`IsCorrect` <=> BINARY (s.`IsCorrect`)) AND
                   (BINARY c.`AttemptedAt` <=> BINARY (s.`AttemptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyRequestT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyRequestT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyRequestT` s LEFT JOIN `wa_p04_candidate`.`FTPrivacyRequestT` c ON c.`RequestID` = s.`RequestID`
        WHERE c.`RequestID` IS NULL OR NOT ((BINARY c.`RequestID` <=> BINARY (s.`RequestID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`ContactID` <=> BINARY (s.`ContactID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`RequestedAction` <=> BINARY (s.`RequestedAction`)) AND
                   (BINARY c.`ProposedKeyCode` <=> BINARY (s.`ProposedKeyCode`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`RequestedByUserID` <=> BINARY (s.`RequestedByUserID`)) AND
                   (BINARY c.`RequestedAt` <=> BINARY (s.`RequestedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (CASE WHEN s.RespondedAt IS NULL THEN LEAST(s.ExpiresAt, DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) ELSE s.ExpiresAt END)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTRecordArchiveT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTRecordArchiveT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTRecordArchiveT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTRecordArchiveT` s LEFT JOIN `wa_p04_candidate`.`FTRecordArchiveT` c ON c.`ArchiveID` = s.`ArchiveID`
        WHERE c.`ArchiveID` IS NULL OR NOT ((BINARY c.`ArchiveID` <=> BINARY (s.`ArchiveID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`EntityType` <=> BINARY (s.`EntityType`)) AND
                   (BINARY c.`EntityID` <=> BINARY (s.`EntityID`)) AND
                   (BINARY c.`AffectedPersonID` <=> BINARY (s.`AffectedPersonID`)) AND
                   (BINARY c.`OriginalCreatedByUserID` <=> BINARY (s.`OriginalCreatedByUserID`)) AND
                   (BINARY c.`ChangedByUserID` <=> BINARY (s.`ChangedByUserID`)) AND
                   (BINARY c.`ChangeType` <=> BINARY (s.`ChangeType`)) AND
                   (BINARY c.`BeforeData` <=> BINARY (s.`BeforeData`)) AND
                   (BINARY c.`AfterData` <=> BINARY (s.`AfterData`)) AND
                   (BINARY c.`ArchivedAt` <=> BINARY (s.`ArchivedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`RestoredAt` <=> BINARY (s.`RestoredAt`)) AND
                   (BINARY c.`RestoredByUserID` <=> BINARY (s.`RestoredByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTRecordArchiveT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTTreeMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTTreeMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTTreeMergeT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTTreeMergeT` s LEFT JOIN `wa_p04_candidate`.`FTTreeMergeT` c ON c.`TreeMergeID` = s.`TreeMergeID`
        WHERE c.`TreeMergeID` IS NULL OR NOT ((BINARY c.`TreeMergeID` <=> BINARY (s.`TreeMergeID`)) AND
                   (BINARY c.`SourceFamilyTreeID` <=> BINARY (s.`SourceFamilyTreeID`)) AND
                   (BINARY c.`SurvivingFamilyTreeID` <=> BINARY (s.`SurvivingFamilyTreeID`)) AND
                   (BINARY c.`MergedByUserID` <=> BINARY (s.`MergedByUserID`)) AND
                   (BINARY c.`MergedAt` <=> BINARY (s.`MergedAt`)) AND
                   (BINARY c.`Status` <=> BINARY (s.`Status`)) AND
                   (BINARY c.`BridgeJSON` <=> BINARY (s.`BridgeJSON`)) AND
                   (BINARY c.`DecisionsJSON` <=> BINARY (s.`DecisionsJSON`)) AND
                   (BINARY c.`MergeSnapshot` <=> BINARY (s.`MergeSnapshot`)) AND
                   (BINARY c.`CreatedR2KeysJSON` <=> BINARY (s.`CreatedR2KeysJSON`)) AND
                   (BINARY c.`UndoneByUserID` <=> BINARY (s.`UndoneByUserID`)) AND
                   (BINARY c.`UndoneAt` <=> BINARY (s.`UndoneAt`)) AND
                   (BINARY c.`UndoNote` <=> BINARY (s.`UndoNote`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTTreeMergeT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FamilyTreeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FamilyTreeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FamilyTreeT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FamilyTreeT` s LEFT JOIN `wa_p04_candidate`.`FamilyTreeT` c ON c.`FamilyTreeID` = s.`FamilyTreeID`
        WHERE c.`FamilyTreeID` IS NULL OR NOT ((BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`FamilyTreeCode` <=> BINARY (s.`FamilyTreeCode`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`LastActivityAt` <=> BINARY (s.`LastActivityAt`)) AND
                   (BINARY c.`LastActivityByUserID` <=> BINARY (s.`LastActivityByUserID`)) AND
                   (BINARY c.`Status` <=> BINARY (s.`Status`)) AND
                   (BINARY c.`MergedIntoFamilyTreeID` <=> BINARY (s.`MergedIntoFamilyTreeID`)) AND
                   (BINARY c.`MergedAt` <=> BINARY (s.`MergedAt`)) AND
                   (BINARY c.`MergedByUserID` <=> BINARY (s.`MergedByUserID`)) AND
                   (BINARY c.`WarningSentAt` <=> BINARY (s.`WarningSentAt`)) AND
                   (BINARY c.`RetentionExtendedUntil` <=> BINARY (s.`RetentionExtendedUntil`)) AND
                   (BINARY c.`PendingDeletionAt` <=> BINARY (s.`PendingDeletionAt`)) AND
                   (BINARY c.`ScheduledDeletionAt` <=> BINARY (s.`ScheduledDeletionAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FamilyTreeT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationSuppressionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationSuppressionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationSuppressionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationSuppressionT` s LEFT JOIN `wa_p04_candidate`.`NotificationSuppressionT` c ON c.`NotificationSuppressionID` = s.`NotificationSuppressionID`
        WHERE c.`NotificationSuppressionID` IS NULL OR NOT ((BINARY c.`NotificationSuppressionID` <=> BINARY (s.`NotificationSuppressionID`)) AND
                   (BINARY c.`DestinationType` <=> BINARY (s.`DestinationType`)) AND
                   (BINARY c.`DestinationValue` <=> BINARY (s.`DestinationValue`)) AND
                   (BINARY c.`DestinationKey` <=> BINARY (s.`DestinationKey`)) AND
                   (BINARY c.`NotificationCategory` <=> BINARY (s.`NotificationCategory`)) AND
                   (BINARY c.`Channel` <=> BINARY (s.`Channel`)) AND
                   (BINARY c.`Reason` <=> BINARY (s.`Reason`)) AND
                   (BINARY c.`IsActive` <=> BINARY (s.`IsActive`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationSuppressionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`SubscriptionPlanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SubscriptionPlanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SubscriptionPlanT` s LEFT JOIN `wa_p04_candidate`.`SubscriptionPlanT` c ON c.`PlanID` = s.`PlanID`
        WHERE c.`PlanID` IS NULL OR NOT ((BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`PlanName` <=> BINARY (s.`PlanName`)) AND
                   (BINARY c.`PlanLevel` <=> BINARY (s.`PlanLevel`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`SystemSettingsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SystemSettingsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SystemSettingsT` s LEFT JOIN `wa_p04_candidate`.`SystemSettingsT` c ON c.`SettingKey` = s.`SettingKey`
        WHERE c.`SettingKey` IS NULL OR NOT ((BINARY c.`SettingKey` <=> BINARY (s.`SettingKey`)) AND
                   (BINARY c.`SettingValue` <=> BINARY (s.`SettingValue`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAVersionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAVersionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAVersionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAVersionT` s LEFT JOIN `wa_p04_candidate`.`TNNAVersionT` c ON c.`TNNAVersionID` = s.`TNNAVersionID`
        WHERE c.`TNNAVersionID` IS NULL OR NOT ((BINARY c.`TNNAVersionID` <=> BINARY (s.`TNNAVersionID`)) AND
                   (BINARY c.`VersionCode` <=> BINARY (s.`VersionCode`)) AND
                   (BINARY c.`VersionName` <=> BINARY (s.`VersionName`)) AND
                   (BINARY c.`MinimumSupportedVersionCode` <=> BINARY (s.`MinimumSupportedVersionCode`)) AND
                   (BINARY c.`DownloadUrl` <=> BINARY (s.`DownloadUrl`)) AND
                   (BINARY c.`ReleaseNotes` <=> BINARY (s.`ReleaseNotes`)) AND
                   (BINARY c.`IsCurrent` <=> BINARY (s.`IsCurrent`)) AND
                   (BINARY c.`ReleasedAt` <=> BINARY (s.`ReleasedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAVersionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UsersT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UsersT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UsersT` s LEFT JOIN `wa_p04_candidate`.`UsersT` c ON c.`UserID` = s.`UserID`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserName` <=> BINARY (s.`UserName`)) AND
                   (BINARY c.`PasswordHash` <=> BINARY (s.`PasswordHash`)) AND
                   (BINARY c.`Email` <=> BINARY (s.`Email`)) AND
                   (BINARY c.`Phone1` <=> BINARY (s.`Phone1`)) AND
                   (BINARY c.`Phone2` <=> BINARY (s.`Phone2`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`IsAdministrator` <=> BINARY (CASE WHEN s.UserID = 1 THEN 1 ELSE 0 END))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`ActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ActivitiesT` s LEFT JOIN `wa_p04_candidate`.`ActivitiesT` c ON c.`ActivityID` = s.`ActivityID`
        WHERE c.`ActivityID` IS NULL OR NOT ((BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`Activity` <=> BINARY (s.`Activity`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserActivityID` <=> BINARY (s.`UserActivityID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AppT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`AppT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`AppT` s LEFT JOIN `wa_p04_candidate`.`AppT` c ON c.`AppID` = s.`AppID`
        WHERE c.`AppID` IS NULL OR NOT ((BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`AppKey` <=> BINARY (s.`AppKey`)) AND
                   (BINARY c.`AppName` <=> BINARY (s.`AppName`)) AND
                   (BINARY c.`MinimumPlanID` <=> BINARY (s.`MinimumPlanID`)) AND
                   (BINARY c.`CostCategory` <=> BINARY (s.`CostCategory`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`DevelopmentAvailable` <=> BINARY (s.`DevelopmentAvailable`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetCardT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetCardT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetCardT` s LEFT JOIN `wa_p04_candidate`.`BudgetCardT` c ON c.`CardID` = s.`CardID`
        WHERE c.`CardID` IS NULL OR NOT ((BINARY c.`CardID` <=> BINARY (s.`CardID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserCardID` <=> BINARY (s.`UserCardID`)) AND
                   (BINARY c.`AccountName` <=> BINARY (s.`AccountName`)) AND
                   (BINARY c.`Last4Digits` <=> BINARY (s.`Last4Digits`)) AND
                   (BINARY c.`LastStatementDate` <=> BINARY (s.`LastStatementDate`)) AND
                   (BINARY c.`StatementBalance` <=> BINARY (s.`StatementBalance`)) AND
                   (BINARY c.`PaymentDueDate` <=> BINARY (s.`PaymentDueDate`)) AND
                   (BINARY c.`MinimumPaymentDue` <=> BINARY (s.`MinimumPaymentDue`)) AND
                   (BINARY c.`MinimumPaymentDueChecked` <=> BINARY (s.`MinimumPaymentDueChecked`)) AND
                   (BINARY c.`MinimumPaymentAlternativeAmount` <=> BINARY (s.`MinimumPaymentAlternativeAmount`)) AND
                   (BINARY c.`CreditLineTotal` <=> BINARY (s.`CreditLineTotal`)) AND
                   (BINARY c.`CreditLineAvailable` <=> BINARY (s.`CreditLineAvailable`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetDescriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetDescriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetDescriptionT` s LEFT JOIN `wa_p04_candidate`.`BudgetDescriptionT` c ON c.`DescriptionID` = s.`DescriptionID`
        WHERE c.`DescriptionID` IS NULL OR NOT ((BINARY c.`DescriptionID` <=> BINARY (s.`DescriptionID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserDescriptionID` <=> BINARY (s.`UserDescriptionID`)) AND
                   (BINARY c.`InOrOut` <=> BINARY (s.`InOrOut`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`IsSystemDescription` <=> BINARY (s.`IsSystemDescription`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyInvestmentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyInvestmentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyInvestmentT` s LEFT JOIN `wa_p04_candidate`.`BudgetMyInvestmentT` c ON c.`InvestmentID` = s.`InvestmentID`
        WHERE c.`InvestmentID` IS NULL OR NOT ((BINARY c.`InvestmentID` <=> BINARY (s.`InvestmentID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserInvestmentID` <=> BINARY (s.`UserInvestmentID`)) AND
                   (BINARY c.`Account` <=> BINARY (s.`Account`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetMyMoneyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyMoneyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyMoneyT` s LEFT JOIN `wa_p04_candidate`.`BudgetMyMoneyT` c ON c.`MoneyID` = s.`MoneyID`
        WHERE c.`MoneyID` IS NULL OR NOT ((BINARY c.`MoneyID` <=> BINARY (s.`MoneyID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserMoneyID` <=> BINARY (s.`UserMoneyID`)) AND
                   (BINARY c.`AccountPocket` <=> BINARY (s.`AccountPocket`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceT` s LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceT` c ON c.`RecurrenceID` = s.`RecurrenceID`
        WHERE c.`RecurrenceID` IS NULL OR NOT ((BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserRecurrenceID` <=> BINARY (s.`UserRecurrenceID`)) AND
                   (BINARY c.`FrequencyType` <=> BINARY (s.`FrequencyType`)) AND
                   (BINARY c.`IntervalNumber` <=> BINARY (s.`IntervalNumber`)) AND
                   (BINARY c.`DailyPattern` <=> BINARY (s.`DailyPattern`)) AND
                   (BINARY c.`MonthlyPattern` <=> BINARY (s.`MonthlyPattern`)) AND
                   (BINARY c.`OrdinalPosition` <=> BINARY (s.`OrdinalPosition`)) AND
                   (BINARY c.`OrdinalWeekday` <=> BINARY (s.`OrdinalWeekday`)) AND
                   (BINARY c.`YearlyPattern` <=> BINARY (s.`YearlyPattern`)) AND
                   (BINARY c.`YearMonth` <=> BINARY (s.`YearMonth`)) AND
                   (BINARY c.`YearDay` <=> BINARY (s.`YearDay`)) AND
                   (BINARY c.`RangeType` <=> BINARY (s.`RangeType`)) AND
                   (BINARY c.`OccurrenceCount` <=> BINARY (s.`OccurrenceCount`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTSiblingT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTSiblingT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTSiblingT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTSiblingT` s LEFT JOIN `wa_p04_candidate`.`FTSiblingT` c ON c.`SiblingRelationshipID` = s.`SiblingRelationshipID`
        WHERE c.`SiblingRelationshipID` IS NULL OR NOT ((BINARY c.`SiblingRelationshipID` <=> BINARY (s.`SiblingRelationshipID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`SiblingPersonID` <=> BINARY (s.`SiblingPersonID`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`)) AND
                   (BINARY c.`CreatedByUserID` <=> BINARY (s.`CreatedByUserID`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTSiblingT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`InterestEarnedT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`InterestEarnedT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`InterestEarnedT` s LEFT JOIN `wa_p04_candidate`.`InterestEarnedT` c ON c.`IntErndID` = s.`IntErndID`
        WHERE c.`IntErndID` IS NULL OR NOT ((BINARY c.`IntErndID` <=> BINARY (s.`IntErndID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`CompanyName` <=> BINARY (s.`CompanyName`)) AND
                   (BINARY c.`ContractNumber` <=> BINARY (s.`ContractNumber`)) AND
                   (BINARY c.`DateOpened` <=> BINARY (s.`DateOpened`)) AND
                   (BINARY c.`Rate` <=> BINARY (s.`Rate`)) AND
                   (BINARY c.`UserIntErndID` <=> BINARY (s.`UserIntErndID`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationConsentHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationConsentHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationConsentHistoryT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationConsentHistoryT` s LEFT JOIN `wa_p04_candidate`.`NotificationConsentHistoryT` c ON c.`NotificationConsentHistoryID` = s.`NotificationConsentHistoryID`
        WHERE c.`NotificationConsentHistoryID` IS NULL OR NOT ((BINARY c.`NotificationConsentHistoryID` <=> BINARY (s.`NotificationConsentHistoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`PhoneNumber` <=> BINARY (s.`PhoneNumber`)) AND
                   (BINARY c.`NotificationCategory` <=> BINARY (s.`NotificationCategory`)) AND
                   (BINARY c.`Channel` <=> BINARY (s.`Channel`)) AND
                   (BINARY c.`ConsentAction` <=> BINARY (s.`ConsentAction`)) AND
                   (BINARY c.`ConsentTextVersionID` <=> BINARY (s.`ConsentTextVersionID`)) AND
                   (BINARY c.`Source` <=> BINARY (s.`Source`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationConsentHistoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationHistoryT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationHistoryT` s LEFT JOIN `wa_p04_candidate`.`NotificationHistoryT` c ON c.`NotificationHistoryID` = s.`NotificationHistoryID`
        WHERE c.`NotificationHistoryID` IS NULL OR NOT ((BINARY c.`NotificationHistoryID` <=> BINARY (s.`NotificationHistoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`RecipientEmail` <=> BINARY (s.`RecipientEmail`)) AND
                   (BINARY c.`RecipientPhone` <=> BINARY (s.`RecipientPhone`)) AND
                   (BINARY c.`NotificationCategory` <=> BINARY (s.`NotificationCategory`)) AND
                   (BINARY c.`Channel` <=> BINARY (s.`Channel`)) AND
                   (BINARY c.`Subject` <=> BINARY (s.`Subject`)) AND
                   (BINARY c.`TemplateName` <=> BINARY (s.`TemplateName`)) AND
                   (BINARY c.`RelatedApp` <=> BINARY (s.`RelatedApp`)) AND
                   (BINARY c.`RelatedRecordID` <=> BINARY (s.`RelatedRecordID`)) AND
                   (BINARY c.`NotificationText` <=> BINARY (s.`NotificationText`)) AND
                   (BINARY c.`Status` <=> BINARY (s.`Status`)) AND
                   (BINARY c.`UnsubscribeToken` <=> BINARY (s.`UnsubscribeToken`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`SentAt` <=> BINARY (s.`SentAt`)) AND
                   (BINARY c.`FailureReason` <=> BINARY (s.`FailureReason`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationHistoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`NotificationPreferencesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationPreferencesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationPreferencesT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationPreferencesT` s LEFT JOIN `wa_p04_candidate`.`NotificationPreferencesT` c ON c.`NotificationPreferenceID` = s.`NotificationPreferenceID`
        WHERE c.`NotificationPreferenceID` IS NULL OR NOT ((BINARY c.`NotificationPreferenceID` <=> BINARY (s.`NotificationPreferenceID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`MarketingEmail` <=> BINARY (s.`MarketingEmail`)) AND
                   (BINARY c.`MarketingSMS` <=> BINARY (s.`MarketingSMS`)) AND
                   (BINARY c.`FamilyTreeEmail` <=> BINARY (s.`FamilyTreeEmail`)) AND
                   (BINARY c.`AppNoticeEmail` <=> BINARY (s.`AppNoticeEmail`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationPreferencesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoCodeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoCodeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoCodeT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoCodeT` s LEFT JOIN `wa_p04_candidate`.`PromoCodeT` c ON c.`PromoCodeID` = s.`PromoCodeID`
        WHERE c.`PromoCodeID` IS NULL OR NOT ((BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`Code` <=> BINARY (s.`Code`)) AND
                   (BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`StartDate` <=> BINARY (s.`StartDate`)) AND
                   (BINARY c.`EndDate` <=> BINARY (s.`EndDate`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`MaxUses` <=> BINARY (s.`MaxUses`)) AND
                   (BINARY c.`Uses` <=> BINARY (s.`Uses`)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoCodeT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNADeviceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNADeviceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNADeviceT` s LEFT JOIN `wa_p04_candidate`.`TNNADeviceT` c ON c.`DeviceID` = s.`DeviceID`
        WHERE c.`DeviceID` IS NULL OR NOT ((BINARY c.`DeviceID` <=> BINARY (s.`DeviceID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Platform` <=> BINARY (s.`Platform`)) AND
                   (BINARY c.`AppVersion` <=> BINARY (s.`AppVersion`)) AND
                   (BINARY c.`VersionCode` <=> BINARY (s.`VersionCode`)) AND
                   (BINARY c.`FirstSeenAt` <=> BINARY (s.`FirstSeenAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNAUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAUserT` s LEFT JOIN `wa_p04_candidate`.`TNNAUserT` c ON c.`TNNAUserID` = s.`TNNAUserID`
        WHERE c.`TNNAUserID` IS NULL OR NOT ((BINARY c.`TNNAUserID` <=> BINARY (s.`TNNAUserID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UpdateEmailOptIn` <=> BINARY (s.`UpdateEmailOptIn`)) AND
                   (BINARY c.`FirstRegisteredAt` <=> BINARY (s.`FirstRegisteredAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TrackUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TrackUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TrackUsageT` s LEFT JOIN `wa_p04_candidate`.`TrackUsageT` c ON c.`ID` = s.`ID`
        WHERE c.`ID` IS NULL OR NOT ((BINARY c.`ID` <=> BINARY (s.`ID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Page` <=> BINARY (s.`Page`)) AND
                   (BINARY c.`Action` <=> BINARY (s.`Action`)) AND
                   (BINARY c.`Duration` <=> BINARY (s.`Duration`)) AND
                   (BINARY c.`Timestamp` <=> BINARY (s.`Timestamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserAgreementHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserAgreementHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserAgreementHistoryT` s LEFT JOIN `wa_p04_candidate`.`UserAgreementHistoryT` c ON c.`UserAgreementHistoryID` = s.`UserAgreementHistoryID`
        WHERE c.`UserAgreementHistoryID` IS NULL OR NOT ((BINARY c.`UserAgreementHistoryID` <=> BINARY (s.`UserAgreementHistoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AgreementType` <=> BINARY (s.`AgreementType`)) AND
                   (BINARY c.`ConsentTextVersionID` <=> BINARY (s.`ConsentTextVersionID`)) AND
                   (BINARY c.`AcceptedAt` <=> BINARY (s.`AcceptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSequenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSequenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSequenceT` s LEFT JOIN `wa_p04_candidate`.`UserSequenceT` c ON c.`UserID` = s.`UserID` AND c.`TableName` = s.`TableName`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TableName` <=> BINARY (s.`TableName`)) AND
                   (BINARY c.`NextID` <=> BINARY (s.`NextID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightsT` s LEFT JOIN `wa_p04_candidate`.`WeightsT` c ON c.`WeightID` = s.`WeightID`
        WHERE c.`WeightID` IS NULL OR NOT ((BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`DateWeight` <=> BINARY (s.`DateWeight`)) AND
                   (BINARY c.`Weight` <=> BINARY (s.`Weight`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserWeightID` <=> BINARY (s.`UserWeightID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfCategoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfCategoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfCategoryT` s LEFT JOIN `wa_p04_candidate`.`etfCategoryT` c ON c.`etfCategoryID` = s.`etfCategoryID`
        WHERE c.`etfCategoryID` IS NULL OR NOT ((BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`category` <=> BINARY (s.`category`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetEstimateAllowanceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetEstimateAllowanceT` s LEFT JOIN `wa_p04_candidate`.`BudgetEstimateAllowanceT` c ON c.`EstimateID` = s.`EstimateID`
        WHERE c.`EstimateID` IS NULL OR NOT ((BINARY c.`EstimateID` <=> BINARY (s.`EstimateID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserEstimateID` <=> BINARY (s.`UserEstimateID`)) AND
                   (BINARY c.`InOrOut` <=> BINARY (s.`InOrOut`)) AND
                   (BINARY c.`FromNameOrToName` <=> BINARY (s.`FromNameOrToName`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`DateBegin` <=> BINARY (s.`DateBegin`)) AND
                   (BINARY c.`DateEnd` <=> BINARY (s.`DateEnd`)) AND
                   (BINARY c.`Amount` <=> BINARY (s.`Amount`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetInT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetInT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetInT` s LEFT JOIN `wa_p04_candidate`.`BudgetInT` c ON c.`InID` = s.`InID`
        WHERE c.`InID` IS NULL OR NOT ((BINARY c.`InID` <=> BINARY (s.`InID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserInID` <=> BINARY (s.`UserInID`)) AND
                   (BINARY c.`FromName` <=> BINARY (s.`FromName`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`DateBegin` <=> BINARY (s.`DateBegin`)) AND
                   (BINARY c.`DateEnd` <=> BINARY (s.`DateEnd`)) AND
                   (BINARY c.`Amount` <=> BINARY (s.`Amount`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Estimated` <=> BINARY (s.`Estimated`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLeaseRentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLeaseRentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLeaseRentT` s LEFT JOIN `wa_p04_candidate`.`BudgetLeaseRentT` c ON c.`LeaseRentID` = s.`LeaseRentID`
        WHERE c.`LeaseRentID` IS NULL OR NOT ((BINARY c.`LeaseRentID` <=> BINARY (s.`LeaseRentID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserLeaseRentID` <=> BINARY (s.`UserLeaseRentID`)) AND
                   (BINARY c.`ToName` <=> BINARY (s.`ToName`)) AND
                   (BINARY c.`AgreementDate` <=> BINARY (s.`AgreementDate`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`PaymentDateBegin` <=> BINARY (s.`PaymentDateBegin`)) AND
                   (BINARY c.`PaymentDateEnd` <=> BINARY (s.`PaymentDateEnd`)) AND
                   (BINARY c.`PaymentAmount` <=> BINARY (s.`PaymentAmount`)) AND
                   (BINARY c.`PaymentAmountIsEstimated` <=> BINARY (s.`PaymentAmountIsEstimated`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetLoanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLoanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLoanT` s LEFT JOIN `wa_p04_candidate`.`BudgetLoanT` c ON c.`LoanID` = s.`LoanID`
        WHERE c.`LoanID` IS NULL OR NOT ((BINARY c.`LoanID` <=> BINARY (s.`LoanID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserLoanID` <=> BINARY (s.`UserLoanID`)) AND
                   (BINARY c.`FromName` <=> BINARY (s.`FromName`)) AND
                   (BINARY c.`DateLoan` <=> BINARY (s.`DateLoan`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`LoanAmount` <=> BINARY (s.`LoanAmount`)) AND
                   (BINARY c.`LoanAmountIsEstimated` <=> BINARY (s.`LoanAmountIsEstimated`)) AND
                   (BINARY c.`PaymentDateBegin` <=> BINARY (s.`PaymentDateBegin`)) AND
                   (BINARY c.`PaymentDateEnd` <=> BINARY (s.`PaymentDateEnd`)) AND
                   (BINARY c.`PaymentAmount` <=> BINARY (s.`PaymentAmount`)) AND
                   (BINARY c.`PaymentAmountIsEstimated` <=> BINARY (s.`PaymentAmountIsEstimated`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetOutT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetOutT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetOutT` s LEFT JOIN `wa_p04_candidate`.`BudgetOutT` c ON c.`OutID` = s.`OutID`
        WHERE c.`OutID` IS NULL OR NOT ((BINARY c.`OutID` <=> BINARY (s.`OutID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserOutID` <=> BINARY (s.`UserOutID`)) AND
                   (BINARY c.`ToName` <=> BINARY (s.`ToName`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`DateBegin` <=> BINARY (s.`DateBegin`)) AND
                   (BINARY c.`DateEnd` <=> BINARY (s.`DateEnd`)) AND
                   (BINARY c.`Amount` <=> BINARY (s.`Amount`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Estimated` <=> BINARY (s.`Estimated`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT` s LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceMonthlyDayT` c ON c.`RecurrenceMonthlyDayID` = s.`RecurrenceMonthlyDayID`
        WHERE c.`RecurrenceMonthlyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceMonthlyDayID` <=> BINARY (s.`RecurrenceMonthlyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfMonth` <=> BINARY (s.`DayOfMonth`)) AND
                   (BINARY c.`IsLastDay` <=> BINARY (s.`IsLastDay`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT` s LEFT JOIN `wa_p04_candidate`.`BudgetRecurrenceWeeklyDayT` c ON c.`RecurrenceWeeklyDayID` = s.`RecurrenceWeeklyDayID`
        WHERE c.`RecurrenceWeeklyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceWeeklyDayID` <=> BINARY (s.`RecurrenceWeeklyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfWeek` <=> BINARY (s.`DayOfWeek`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`BudgetSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetSubscriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetSubscriptionT` s LEFT JOIN `wa_p04_candidate`.`BudgetSubscriptionT` c ON c.`SubscriptionID` = s.`SubscriptionID`
        WHERE c.`SubscriptionID` IS NULL OR NOT ((BINARY c.`SubscriptionID` <=> BINARY (s.`SubscriptionID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserSubscriptionID` <=> BINARY (s.`UserSubscriptionID`)) AND
                   (BINARY c.`ToName` <=> BINARY (s.`ToName`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`)) AND
                   (BINARY c.`Amount` <=> BINARY (s.`Amount`)) AND
                   (BINARY c.`DateBegin` <=> BINARY (s.`DateBegin`)) AND
                   (BINARY c.`DateEnd` <=> BINARY (s.`DateEnd`)) AND
                   (BINARY c.`PaymentAccount` <=> BINARY (s.`PaymentAccount`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`AutoRenew` <=> BINARY (s.`AutoRenew`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`Estimated` <=> BINARY (s.`Estimated`)) AND
                   (BINARY c.`Note` <=> BINARY (s.`Note`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PromoRedemptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoRedemptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoRedemptionT` s LEFT JOIN `wa_p04_candidate`.`PromoRedemptionT` c ON c.`PromoRedemptionID` = s.`PromoRedemptionID`
        WHERE c.`PromoRedemptionID` IS NULL OR NOT ((BINARY c.`PromoRedemptionID` <=> BINARY (s.`PromoRedemptionID`)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`RedeemedDate` <=> BINARY (s.`RedeemedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`TNNARefreshTokenT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNARefreshTokenT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNARefreshTokenT` s LEFT JOIN `wa_p04_candidate`.`TNNARefreshTokenT` c ON c.`RefreshTokenID` = s.`RefreshTokenID`
        WHERE c.`RefreshTokenID` IS NULL OR NOT ((BINARY c.`RefreshTokenID` <=> BINARY (s.`RefreshTokenID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`DeviceID` <=> BINARY (s.`DeviceID`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`LastUsedAt` <=> BINARY (s.`LastUsedAt`)) AND
                   (BINARY c.`RevokedAt` <=> BINARY (COALESCE(s.RevokedAt,@wa_p04_cutover)))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSubscriptionT`) + 2),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSubscriptionT` s LEFT JOIN `wa_p04_candidate`.`UserSubscriptionT` c ON c.`UserSubscriptionID` = s.`UserSubscriptionID`
        WHERE c.`UserSubscriptionID` IS NULL OR NOT ((BINARY c.`UserSubscriptionID` <=> BINARY (s.`UserSubscriptionID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`PlanID` <=> BINARY (CASE s.UserID WHEN 1 THEN 4 WHEN 44 THEN 3 WHEN 49 THEN 3 WHEN 51 THEN 3 WHEN 53 THEN 3 WHEN 54 THEN 3 WHEN 56 THEN 3 WHEN 57 THEN 3 WHEN 58 THEN 3 WHEN 61 THEN 3 ELSE s.`PlanID` END)) AND
                   (BINARY c.`AccessType` <=> BINARY (CASE s.UserID WHEN 1 THEN 'ADMIN_GRANT' WHEN 44 THEN 'ADMIN_GRANT' WHEN 49 THEN 'ADMIN_GRANT' WHEN 51 THEN 'ADMIN_GRANT' WHEN 53 THEN 'ADMIN_GRANT' WHEN 54 THEN 'ADMIN_GRANT' WHEN 56 THEN 'ADMIN_GRANT' WHEN 57 THEN 'ADMIN_GRANT' WHEN 58 THEN 'ADMIN_GRANT' WHEN 61 THEN 'ADMIN_GRANT' ELSE s.`AccessType` END)) AND
                   (BINARY c.`StartDate` <=> BINARY (CASE s.UserID WHEN 1 THEN '2026-09-15' WHEN 44 THEN '2026-09-20' WHEN 49 THEN '2026-09-21' WHEN 51 THEN '2026-09-22' WHEN 53 THEN '2026-09-26' WHEN 54 THEN '2026-09-29' WHEN 56 THEN '2026-10-02' WHEN 57 THEN '2026-10-04' WHEN 58 THEN '2026-10-10' WHEN 61 THEN '2026-11-02' ELSE s.`StartDate` END)) AND
                   (BINARY c.`EndDate` <=> BINARY (CASE s.UserID WHEN 1 THEN '2200-01-01' WHEN 44 THEN '2200-01-01' WHEN 49 THEN '2200-01-01' WHEN 51 THEN '2200-01-01' WHEN 53 THEN '2200-01-01' WHEN 54 THEN '2200-01-01' WHEN 56 THEN '2200-01-01' WHEN 57 THEN '2200-01-01' WHEN 58 THEN '2200-01-01' WHEN 61 THEN '2200-01-01' ELSE s.`EndDate` END)) AND
                   (BINARY c.`Active` <=> BINARY (CASE s.UserID WHEN 1 THEN 1 WHEN 44 THEN 1 WHEN 49 THEN 1 WHEN 51 THEN 1 WHEN 53 THEN 1 WHEN 54 THEN 1 WHEN 56 THEN 1 WHEN 57 THEN 1 WHEN 58 THEN 1 WHEN 61 THEN 1 ELSE s.`Active` END)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (CASE s.UserID WHEN 1 THEN NULL WHEN 44 THEN NULL WHEN 49 THEN NULL WHEN 51 THEN NULL WHEN 53 THEN NULL WHEN 54 THEN NULL WHEN 56 THEN NULL WHEN 57 THEN NULL WHEN 58 THEN NULL WHEN 61 THEN NULL ELSE s.`PromoCodeID` END)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`)) AND
                   (BINARY c.`ModifiedDate` <=> BINARY (CASE WHEN s.UserID IN (1,44,49,51,53,54,56,57,58,61) THEN @wa_p04_cutover ELSE s.ModifiedDate END))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserUsageT` s LEFT JOIN `wa_p04_candidate`.`UserUsageT` c ON c.`UsageID` = s.`UsageID`
        WHERE c.`UsageID` IS NULL OR NOT ((BINARY c.`UsageID` <=> BINARY (s.`UsageID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`EventType` <=> BINARY (s.`EventType`)) AND
                   (BINARY c.`Quantity` <=> BINARY (s.`Quantity`)) AND
                   (BINARY c.`Detail` <=> BINARY (s.`Detail`)) AND
                   (BINARY c.`OccurredAt` <=> BINARY (s.`OccurredAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WeightActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightActivitiesT` s LEFT JOIN `wa_p04_candidate`.`WeightActivitiesT` c ON c.`WeightActivityID` = s.`WeightActivityID`
        WHERE c.`WeightActivityID` IS NULL OR NOT ((BINARY c.`WeightActivityID` <=> BINARY (s.`WeightActivityID`)) AND
                   (BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfSymbolT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfSymbolT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfSymbolT` s LEFT JOIN `wa_p04_candidate`.`etfSymbolT` c ON c.`etfSymbolID` = s.`etfSymbolID`
        WHERE c.`etfSymbolID` IS NULL OR NOT ((BINARY c.`etfSymbolID` <=> BINARY (s.`etfSymbolID`)) AND
                   (BINARY c.`symbol` <=> BINARY (s.`symbol`)) AND
                   (BINARY c.`name` <=> BINARY (s.`name`)) AND
                   (BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`listDate` <=> BINARY (s.`listDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`etfActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: row count mismatch';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfActivityT` s LEFT JOIN `wa_p04_candidate`.`etfActivityT` c ON c.`etfActivityID` = s.`etfActivityID`
        WHERE c.`etfActivityID` IS NULL OR NOT ((BINARY c.`etfActivityID` <=> BINARY (s.`etfActivityID`)) AND
                   (BINARY c.`UserEtfActivityID` <=> BINARY (s.`UserEtfActivityID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`etfSymbolID` <=> BINARY (s.`etfSymbolID`)) AND
                   (BINARY c.`TransactionType` <=> BINARY (s.`TransactionType`)) AND
                   (BINARY c.`TransactionDate` <=> BINARY (s.`TransactionDate`)) AND
                   (BINARY c.`Shares` <=> BINARY (s.`Shares`)) AND
                   (BINARY c.`PurchaseCost` <=> BINARY (s.`PurchaseCost`)) AND
                   (BINARY c.`SalePrice` <=> BINARY (s.`SalePrice`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferAuditT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminTransferAuditT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`FTPrivacyUnlockT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginIpRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginIpRateT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginRateT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`LoginVerificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetRateT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetRateT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`PasswordResetT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PasswordResetT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WebRefreshTokenT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebRefreshTokenT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`WebSessionT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WebSessionT: expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSecurityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UsersT`) AND NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`UserSecurityT` WHERE SecurityVersion <> 1 OR UpdatedAt <> @wa_p04_cutover)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSecurityT initialization';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`AdminTransferStateT`) = 1 AND EXISTS (SELECT 1 FROM `wa_p04_candidate`.`AdminTransferStateT` WHERE ControlID = 1 AND `InitiatorUserID` IS NULL AND `InitiatorUserName` IS NULL AND `InitiatorSessionPublicID` IS NULL AND `TargetUserID` IS NULL AND `TargetUserName` IS NULL AND `TokenHash` IS NULL AND `CreatedAt` IS NULL AND `ExpiresAt` IS NULL AND `CompletedAt` IS NULL AND `CancelledAt` IS NULL)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Admin transfer initialization';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 1 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 1';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 40 AND `PlanID` <=> 4 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2030-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 40';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 42 AND `PlanID` <=> 3 AND `AccessType` <=> 'PROMO' AND `StartDate` <=> '2026-09-15' AND `EndDate` <=> '2026-12-31' AND `Active` <=> 1 AND `PromoCodeID` <=> 1) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 42';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 43 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL AND CreatedDate = @wa_p04_cutover AND ModifiedDate = @wa_p04_cutover) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 43';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 44 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-20' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 44';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 45 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-19' AND `EndDate` <=> '2026-10-19' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 45';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 48 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-16' AND `EndDate` <=> '2026-10-16' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 48';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 49 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-21' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 49';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 51 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-22' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 51';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 52 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-19' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL AND CreatedDate = @wa_p04_cutover AND ModifiedDate = @wa_p04_cutover) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 52';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 53 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-26' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 53';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 54 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 54';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 55 AND `PlanID` <=> 3 AND `AccessType` <=> 'DEVELOPMENT_TRIAL' AND `StartDate` <=> '2026-09-29' AND `EndDate` <=> '2026-10-29' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 55';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 56 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 56';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 57 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-04' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 57';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 58 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-10-10' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 58';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_candidate`.`UserSubscriptionT` WHERE UserID = 61 AND `PlanID` <=> 3 AND `AccessType` <=> 'ADMIN_GRANT' AND `StartDate` <=> '2026-11-02' AND `EndDate` <=> '2200-01-01' AND `Active` <=> 1 AND `PromoCodeID` <=> NULL) = 1),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription matrix ID 61';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`ActivitiesT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='ActivitiesT' WHERE x.`UserActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserActivityID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetCardT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetCardT' WHERE x.`UserCardID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserCardID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetDescriptionT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetDescriptionT' WHERE x.`UserDescriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserDescriptionID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetEstimateAllowanceT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetEstimateAllowanceT' WHERE x.`UserEstimateID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEstimateID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetInT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetInT' WHERE x.`UserInID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetLeaseRentT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLeaseRentT' WHERE x.`UserLeaseRentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLeaseRentID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetLoanT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetLoanT' WHERE x.`UserLoanID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserLoanID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetMyInvestmentT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyInvestmentT' WHERE x.`UserInvestmentID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserInvestmentID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetMyMoneyT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetMyMoneyT' WHERE x.`UserMoneyID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserMoneyID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetOutT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetOutT' WHERE x.`UserOutID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserOutID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetRecurrenceT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetRecurrenceT' WHERE x.`UserRecurrenceID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserRecurrenceID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`BudgetSubscriptionT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='BudgetSubscriptionT' WHERE x.`UserSubscriptionID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserSubscriptionID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`InterestEarnedT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='InterestEarnedT' WHERE x.`UserIntErndID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserIntErndID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`WeightsT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='WeightsT' WHERE x.`UserWeightID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserWeightID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`UserSequenceT` u ON u.UserID=x.UserID AND u.TableName='etfActivityT' WHERE x.`UserEtfActivityID` IS NOT NULL AND COALESCE(u.NextID,0)<x.`UserEtfActivityID`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: sequence floor';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`WeightActivitiesT` x LEFT JOIN `wa_p04_candidate`.`WeightsT` y ON x.`WeightID`=y.`WeightID` WHERE x.`WeightID` IS NOT NULL AND (y.`WeightID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: ownership WeightID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`WeightActivitiesT` x LEFT JOIN `wa_p04_candidate`.`ActivitiesT` y ON x.`ActivityID`=y.`ActivityID` WHERE x.`ActivityID` IS NOT NULL AND (y.`ActivityID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: ownership ActivityID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: ownership etfCategoryID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`etfActivityT` x LEFT JOIN `wa_p04_candidate`.`etfSymbolT` y ON x.`etfSymbolID`=y.`etfSymbolID` WHERE x.`etfSymbolID` IS NOT NULL AND (y.`etfSymbolID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: ownership etfSymbolID';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_candidate`.`etfSymbolT` x LEFT JOIN `wa_p04_candidate`.`etfCategoryT` y ON x.`etfCategoryID`=y.`etfCategoryID` WHERE x.`etfCategoryID` IS NOT NULL AND (y.`etfCategoryID` IS NULL OR NOT (x.UserID <=> y.UserID)))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: ownership etfCategoryID';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT(UserID,':',UserName) ORDER BY UserID SEPARATOR '|'),256) FROM `wa_p04_source`.`UsersT`) = '4579f8d7c954218cc3d18ea9fcaf346b4b6896dba390b212cef7169436f7d204'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source account identity changed';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT_WS(':',UserSubscriptionID,UserID,PlanID,AccessType,StartDate,COALESCE(CAST(EndDate AS CHAR),'~'),Active,COALESCE(CAST(PromoCodeID AS CHAR),'~')) ORDER BY UserSubscriptionID SEPARATOR '|'),256) FROM `wa_p04_source`.`UserSubscriptionT`) = 'dffb8238022a6660e453ad64b2aa9e091e151cdfc4bc9fa18097bfc529927551'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Source subscription changed';
    END IF;
    COMMIT;
    SELECT 'PASS_CANDIDATE_DATA' AS Result, @wa_p04_cutover AS CutoverUTC;
END//
DELIMITER ;
