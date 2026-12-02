-- P04 pre-write recovery clone scrub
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_recovery' AND TABLE_TYPE = 'BASE TABLE' AND ENGINE = 'InnoDB') = 66 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'wa_p04_recovery') = 66 AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'wa_p04_recovery') = 620 AND (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'wa_p04_recovery') = 63),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'wa_p04_recovery: inventory mismatch';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT(UserID,':',UserName) ORDER BY UserID SEPARATOR '|'),256) FROM `wa_p04_source`.`UsersT`) = '4579f8d7c954218cc3d18ea9fcaf346b4b6896dba390b212cef7169436f7d204'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account identity drift';
    END IF;
    IF NOT (COALESCE(((SELECT SHA2(GROUP_CONCAT(CONCAT_WS(':',UserSubscriptionID,UserID,PlanID,AccessType,StartDate,COALESCE(CAST(EndDate AS CHAR),'~'),Active,COALESCE(CAST(PromoCodeID AS CHAR),'~')) ORDER BY UserSubscriptionID SEPARATOR '|'),256) FROM `wa_p04_source`.`UserSubscriptionT`) = 'dffb8238022a6660e453ad64b2aa9e091e151cdfc4bc9fa18097bfc529927551'),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription drift';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`ActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ActivitiesT` s LEFT JOIN `wa_p04_recovery`.`ActivitiesT` c ON c.`ActivityID` = s.`ActivityID`
        WHERE c.`ActivityID` IS NULL OR NOT ((BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`Activity` <=> BINARY (s.`Activity`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserActivityID` <=> BINARY (s.`UserActivityID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`AdminSubscriptionGrantT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`AdminSubscriptionGrantT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminSubscriptionGrantT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`AdminSubscriptionGrantT` s LEFT JOIN `wa_p04_recovery`.`AdminSubscriptionGrantT` c ON c.`AdminSubscriptionGrantID` = s.`AdminSubscriptionGrantID`
        WHERE c.`AdminSubscriptionGrantID` IS NULL OR NOT ((BINARY c.`AdminSubscriptionGrantID` <=> BINARY (s.`AdminSubscriptionGrantID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`GrantStartDate` <=> BINARY (s.`GrantStartDate`)) AND
                   (BINARY c.`GrantEndDate` <=> BINARY (s.`GrantEndDate`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`GrantedByUserID` <=> BINARY (s.`GrantedByUserID`)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`)) AND
                   (BINARY c.`ModifiedDate` <=> BINARY (s.`ModifiedDate`)) AND
                   (BINARY c.`ModifiedByUserID` <=> BINARY (s.`ModifiedByUserID`)) AND
                   (BINARY c.`RevokedDate` <=> BINARY (s.`RevokedDate`)) AND
                   (BINARY c.`RevokedByUserID` <=> BINARY (s.`RevokedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminSubscriptionGrantT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`AppT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`AppT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`AppT` s LEFT JOIN `wa_p04_recovery`.`AppT` c ON c.`AppID` = s.`AppID`
        WHERE c.`AppID` IS NULL OR NOT ((BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`AppKey` <=> BINARY (s.`AppKey`)) AND
                   (BINARY c.`AppName` <=> BINARY (s.`AppName`)) AND
                   (BINARY c.`MinimumPlanID` <=> BINARY (s.`MinimumPlanID`)) AND
                   (BINARY c.`CostCategory` <=> BINARY (s.`CostCategory`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`DevelopmentAvailable` <=> BINARY (s.`DevelopmentAvailable`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetCardT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetCardT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetCardT` s LEFT JOIN `wa_p04_recovery`.`BudgetCardT` c ON c.`CardID` = s.`CardID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetDescriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetDescriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetDescriptionT` s LEFT JOIN `wa_p04_recovery`.`BudgetDescriptionT` c ON c.`DescriptionID` = s.`DescriptionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetEstimateAllowanceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetEstimateAllowanceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetEstimateAllowanceT` s LEFT JOIN `wa_p04_recovery`.`BudgetEstimateAllowanceT` c ON c.`EstimateID` = s.`EstimateID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetInT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetInT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetInT` s LEFT JOIN `wa_p04_recovery`.`BudgetInT` c ON c.`InID` = s.`InID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetLeaseRentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLeaseRentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLeaseRentT` s LEFT JOIN `wa_p04_recovery`.`BudgetLeaseRentT` c ON c.`LeaseRentID` = s.`LeaseRentID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetLoanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLoanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLoanT` s LEFT JOIN `wa_p04_recovery`.`BudgetLoanT` c ON c.`LoanID` = s.`LoanID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetMyInvestmentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyInvestmentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyInvestmentT` s LEFT JOIN `wa_p04_recovery`.`BudgetMyInvestmentT` c ON c.`InvestmentID` = s.`InvestmentID`
        WHERE c.`InvestmentID` IS NULL OR NOT ((BINARY c.`InvestmentID` <=> BINARY (s.`InvestmentID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserInvestmentID` <=> BINARY (s.`UserInvestmentID`)) AND
                   (BINARY c.`Account` <=> BINARY (s.`Account`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetMyMoneyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyMoneyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyMoneyT` s LEFT JOIN `wa_p04_recovery`.`BudgetMyMoneyT` c ON c.`MoneyID` = s.`MoneyID`
        WHERE c.`MoneyID` IS NULL OR NOT ((BINARY c.`MoneyID` <=> BINARY (s.`MoneyID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserMoneyID` <=> BINARY (s.`UserMoneyID`)) AND
                   (BINARY c.`AccountPocket` <=> BINARY (s.`AccountPocket`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetOutT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetOutT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetOutT` s LEFT JOIN `wa_p04_recovery`.`BudgetOutT` c ON c.`OutID` = s.`OutID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceMonthlyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceMonthlyDayT` c ON c.`RecurrenceMonthlyDayID` = s.`RecurrenceMonthlyDayID`
        WHERE c.`RecurrenceMonthlyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceMonthlyDayID` <=> BINARY (s.`RecurrenceMonthlyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfMonth` <=> BINARY (s.`DayOfMonth`)) AND
                   (BINARY c.`IsLastDay` <=> BINARY (s.`IsLastDay`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceT` c ON c.`RecurrenceID` = s.`RecurrenceID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceWeeklyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceWeeklyDayT` c ON c.`RecurrenceWeeklyDayID` = s.`RecurrenceWeeklyDayID`
        WHERE c.`RecurrenceWeeklyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceWeeklyDayID` <=> BINARY (s.`RecurrenceWeeklyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfWeek` <=> BINARY (s.`DayOfWeek`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetSubscriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetSubscriptionT` s LEFT JOIN `wa_p04_recovery`.`BudgetSubscriptionT` c ON c.`SubscriptionID` = s.`SubscriptionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`ConsentTextVersionsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ConsentTextVersionsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ConsentTextVersionsT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ConsentTextVersionsT` s LEFT JOIN `wa_p04_recovery`.`ConsentTextVersionsT` c ON c.`ConsentTextVersionID` = s.`ConsentTextVersionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfActivityT` s LEFT JOIN `wa_p04_recovery`.`etfActivityT` c ON c.`etfActivityID` = s.`etfActivityID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfCategoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfCategoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfCategoryT` s LEFT JOIN `wa_p04_recovery`.`etfCategoryT` c ON c.`etfCategoryID` = s.`etfCategoryID`
        WHERE c.`etfCategoryID` IS NULL OR NOT ((BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`category` <=> BINARY (s.`category`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfSymbolT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfSymbolT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfSymbolT` s LEFT JOIN `wa_p04_recovery`.`etfSymbolT` c ON c.`etfSymbolID` = s.`etfSymbolID`
        WHERE c.`etfSymbolID` IS NULL OR NOT ((BINARY c.`etfSymbolID` <=> BINARY (s.`etfSymbolID`)) AND
                   (BINARY c.`symbol` <=> BINARY (s.`symbol`)) AND
                   (BINARY c.`name` <=> BINARY (s.`name`)) AND
                   (BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`listDate` <=> BINARY (s.`listDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FamilyTreeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FamilyTreeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FamilyTreeT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FamilyTreeT` s LEFT JOIN `wa_p04_recovery`.`FamilyTreeT` c ON c.`FamilyTreeID` = s.`FamilyTreeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTContactEmailVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactEmailVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactEmailVerificationT` s LEFT JOIN `wa_p04_recovery`.`FTContactEmailVerificationT` c ON c.`VerificationID` = s.`VerificationID`
        WHERE c.`VerificationID` IS NULL OR NOT ((BINARY c.`VerificationID` <=> BINARY (s.`VerificationID`)) AND
                   (BINARY c.`ContactID` <=> BINARY (s.`ContactID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`RequestedByUserID` <=> BINARY (s.`RequestedByUserID`)) AND
                   (BINARY c.`RequestedAt` <=> BINARY (s.`RequestedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTContactT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactT` s LEFT JOIN `wa_p04_recovery`.`FTContactT` c ON c.`ContactID` = s.`ContactID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTEventPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventPersonT` s LEFT JOIN `wa_p04_recovery`.`FTEventPersonT` c ON c.`EventPersonID` = s.`EventPersonID`
        WHERE c.`EventPersonID` IS NULL OR NOT ((BINARY c.`EventPersonID` <=> BINARY (s.`EventPersonID`)) AND
                   (BINARY c.`EventID` <=> BINARY (s.`EventID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`PersonRole` <=> BINARY (s.`PersonRole`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTEventT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventT` s LEFT JOIN `wa_p04_recovery`.`FTEventT` c ON c.`EventID` = s.`EventID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreeActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeActivityT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeActivityT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreeActivityT` c ON c.`ActivityID` = s.`ActivityID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreePersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreePersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreePersonT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreePersonT` c ON c.`FamilyTreePersonID` = s.`FamilyTreePersonID`
        WHERE c.`FamilyTreePersonID` IS NULL OR NOT ((BINARY c.`FamilyTreePersonID` <=> BINARY (s.`FamilyTreePersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`OriginFamilyTreeID` <=> BINARY (s.`OriginFamilyTreeID`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreeUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeUserT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreeUserT` c ON c.`FamilyTreeUserID` = s.`FamilyTreeUserID`
        WHERE c.`FamilyTreeUserID` IS NULL OR NOT ((BINARY c.`FamilyTreeUserID` <=> BINARY (s.`FamilyTreeUserID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`JoinedAt` <=> BINARY (s.`JoinedAt`)) AND
                   (BINARY c.`LastActivityAt` <=> BINARY (s.`LastActivityAt`)) AND
                   (BINARY c.`IsActive` <=> BINARY (s.`IsActive`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTImageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTImageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTImageT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTImageT` s LEFT JOIN `wa_p04_recovery`.`FTImageT` c ON c.`ImageID` = s.`ImageID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNetworkT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkT` s LEFT JOIN `wa_p04_recovery`.`FTNetworkT` c ON c.`NetworkID` = s.`NetworkID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNetworkVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkVerificationT` s LEFT JOIN `wa_p04_recovery`.`FTNetworkVerificationT` c ON c.`NetworkVerificationID` = s.`NetworkVerificationID`
        WHERE c.`NetworkVerificationID` IS NULL OR NOT ((BINARY c.`NetworkVerificationID` <=> BINARY (s.`NetworkVerificationID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`EmailAddress` <=> BINARY (s.`EmailAddress`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`RequestedByUserID` <=> BINARY (s.`RequestedByUserID`)) AND
                   (BINARY c.`RequestedAt` <=> BINARY (s.`RequestedAt`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNotificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNotificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNotificationT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNotificationT` s LEFT JOIN `wa_p04_recovery`.`FTNotificationT` c ON c.`NotificationID` = s.`NotificationID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTParentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTParentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTParentT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTParentT` s LEFT JOIN `wa_p04_recovery`.`FTParentT` c ON c.`ParentRelationshipID` = s.`ParentRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPartnerT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPartnerT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPartnerT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPartnerT` s LEFT JOIN `wa_p04_recovery`.`FTPartnerT` c ON c.`PartnerRelationshipID` = s.`PartnerRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonMergeT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonMergeT` s LEFT JOIN `wa_p04_recovery`.`FTPersonMergeT` c ON c.`PersonMergeID` = s.`PersonMergeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonPrivacyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonPrivacyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonPrivacyT` s LEFT JOIN `wa_p04_recovery`.`FTPersonPrivacyT` c ON c.`PersonID` = s.`PersonID`
        WHERE c.`PersonID` IS NULL OR NOT ((BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`IsPrivate` <=> BINARY (s.`IsPrivate`)) AND
                   (BINARY c.`KeyCode` <=> BINARY (s.`KeyCode`)) AND
                   (BINARY c.`VerifiedAt` <=> BINARY (s.`VerifiedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonT` s LEFT JOIN `wa_p04_recovery`.`FTPersonT` c ON c.`PersonID` = s.`PersonID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPetT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPetT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPetT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPetT` s LEFT JOIN `wa_p04_recovery`.`FTPetT` c ON c.`PetID` = s.`PetID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyAttemptT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyAttemptT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyAttemptT` s LEFT JOIN `wa_p04_recovery`.`FTPrivacyAttemptT` c ON c.`AttemptID` = s.`AttemptID`
        WHERE c.`AttemptID` IS NULL OR NOT ((BINARY c.`AttemptID` <=> BINARY (s.`AttemptID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`IsCorrect` <=> BINARY (s.`IsCorrect`)) AND
                   (BINARY c.`AttemptedAt` <=> BINARY (s.`AttemptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyRequestT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyRequestT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyRequestT` s LEFT JOIN `wa_p04_recovery`.`FTPrivacyRequestT` c ON c.`RequestID` = s.`RequestID`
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
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`RespondedAt` <=> BINARY (s.`RespondedAt`)) AND
                   (BINARY c.`Response` <=> BINARY (s.`Response`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyUnlockT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyUnlockT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyUnlockT` s LEFT JOIN `wa_p04_recovery`.`FTPrivacyUnlockT` c ON c.`PersonID` = s.`PersonID` AND c.`UserID` = s.`UserID` AND c.`SessionHash` = s.`SessionHash`
        WHERE c.`PersonID` IS NULL OR NOT ((BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`SessionHash` <=> BINARY (s.`SessionHash`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTRecordArchiveT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTRecordArchiveT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTRecordArchiveT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTRecordArchiveT` s LEFT JOIN `wa_p04_recovery`.`FTRecordArchiveT` c ON c.`ArchiveID` = s.`ArchiveID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTSiblingT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTSiblingT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTSiblingT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTSiblingT` s LEFT JOIN `wa_p04_recovery`.`FTSiblingT` c ON c.`SiblingRelationshipID` = s.`SiblingRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTTreeMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTTreeMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTTreeMergeT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTTreeMergeT` s LEFT JOIN `wa_p04_recovery`.`FTTreeMergeT` c ON c.`TreeMergeID` = s.`TreeMergeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`InterestEarnedT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`InterestEarnedT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`InterestEarnedT` s LEFT JOIN `wa_p04_recovery`.`InterestEarnedT` c ON c.`IntErndID` = s.`IntErndID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`LoginVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`LoginVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`LoginVerificationT` s LEFT JOIN `wa_p04_recovery`.`LoginVerificationT` c ON c.`VerificationID` = s.`VerificationID`
        WHERE c.`VerificationID` IS NULL OR NOT ((BINARY c.`VerificationID` <=> BINARY (s.`VerificationID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`VerificationCode` <=> BINARY (s.`VerificationCode`)) AND
                   (BINARY c.`TempToken` <=> BINARY (s.`TempToken`)) AND
                   (BINARY c.`IsVerified` <=> BINARY (s.`IsVerified`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationConsentHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationConsentHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationConsentHistoryT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationConsentHistoryT` s LEFT JOIN `wa_p04_recovery`.`NotificationConsentHistoryT` c ON c.`NotificationConsentHistoryID` = s.`NotificationConsentHistoryID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationHistoryT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationHistoryT` s LEFT JOIN `wa_p04_recovery`.`NotificationHistoryT` c ON c.`NotificationHistoryID` = s.`NotificationHistoryID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationPreferencesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationPreferencesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationPreferencesT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationPreferencesT` s LEFT JOIN `wa_p04_recovery`.`NotificationPreferencesT` c ON c.`NotificationPreferenceID` = s.`NotificationPreferenceID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationSuppressionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationSuppressionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationSuppressionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationSuppressionT` s LEFT JOIN `wa_p04_recovery`.`NotificationSuppressionT` c ON c.`NotificationSuppressionID` = s.`NotificationSuppressionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`PromoCodeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoCodeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoCodeT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoCodeT` s LEFT JOIN `wa_p04_recovery`.`PromoCodeT` c ON c.`PromoCodeID` = s.`PromoCodeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`PromoRedemptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoRedemptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoRedemptionT` s LEFT JOIN `wa_p04_recovery`.`PromoRedemptionT` c ON c.`PromoRedemptionID` = s.`PromoRedemptionID`
        WHERE c.`PromoRedemptionID` IS NULL OR NOT ((BINARY c.`PromoRedemptionID` <=> BINARY (s.`PromoRedemptionID`)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`RedeemedDate` <=> BINARY (s.`RedeemedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`SubscriptionPlanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SubscriptionPlanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SubscriptionPlanT` s LEFT JOIN `wa_p04_recovery`.`SubscriptionPlanT` c ON c.`PlanID` = s.`PlanID`
        WHERE c.`PlanID` IS NULL OR NOT ((BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`PlanName` <=> BINARY (s.`PlanName`)) AND
                   (BINARY c.`PlanLevel` <=> BINARY (s.`PlanLevel`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`SystemSettingsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SystemSettingsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SystemSettingsT` s LEFT JOIN `wa_p04_recovery`.`SystemSettingsT` c ON c.`SettingKey` = s.`SettingKey`
        WHERE c.`SettingKey` IS NULL OR NOT ((BINARY c.`SettingKey` <=> BINARY (s.`SettingKey`)) AND
                   (BINARY c.`SettingValue` <=> BINARY (s.`SettingValue`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNADeviceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNADeviceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNADeviceT` s LEFT JOIN `wa_p04_recovery`.`TNNADeviceT` c ON c.`DeviceID` = s.`DeviceID`
        WHERE c.`DeviceID` IS NULL OR NOT ((BINARY c.`DeviceID` <=> BINARY (s.`DeviceID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Platform` <=> BINARY (s.`Platform`)) AND
                   (BINARY c.`AppVersion` <=> BINARY (s.`AppVersion`)) AND
                   (BINARY c.`VersionCode` <=> BINARY (s.`VersionCode`)) AND
                   (BINARY c.`FirstSeenAt` <=> BINARY (s.`FirstSeenAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNARefreshTokenT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNARefreshTokenT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNARefreshTokenT` s LEFT JOIN `wa_p04_recovery`.`TNNARefreshTokenT` c ON c.`RefreshTokenID` = s.`RefreshTokenID`
        WHERE c.`RefreshTokenID` IS NULL OR NOT ((BINARY c.`RefreshTokenID` <=> BINARY (s.`RefreshTokenID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`DeviceID` <=> BINARY (s.`DeviceID`)) AND
                   (BINARY c.`TokenHash` <=> BINARY (s.`TokenHash`)) AND
                   (BINARY c.`ExpiresAt` <=> BINARY (s.`ExpiresAt`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`LastUsedAt` <=> BINARY (s.`LastUsedAt`)) AND
                   (BINARY c.`RevokedAt` <=> BINARY (s.`RevokedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNAUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAUserT` s LEFT JOIN `wa_p04_recovery`.`TNNAUserT` c ON c.`TNNAUserID` = s.`TNNAUserID`
        WHERE c.`TNNAUserID` IS NULL OR NOT ((BINARY c.`TNNAUserID` <=> BINARY (s.`TNNAUserID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UpdateEmailOptIn` <=> BINARY (s.`UpdateEmailOptIn`)) AND
                   (BINARY c.`FirstRegisteredAt` <=> BINARY (s.`FirstRegisteredAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNAVersionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAVersionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAVersionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAVersionT` s LEFT JOIN `wa_p04_recovery`.`TNNAVersionT` c ON c.`TNNAVersionID` = s.`TNNAVersionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TrackUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TrackUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TrackUsageT` s LEFT JOIN `wa_p04_recovery`.`TrackUsageT` c ON c.`ID` = s.`ID`
        WHERE c.`ID` IS NULL OR NOT ((BINARY c.`ID` <=> BINARY (s.`ID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Page` <=> BINARY (s.`Page`)) AND
                   (BINARY c.`Action` <=> BINARY (s.`Action`)) AND
                   (BINARY c.`Duration` <=> BINARY (s.`Duration`)) AND
                   (BINARY c.`Timestamp` <=> BINARY (s.`Timestamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserAgreementHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserAgreementHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserAgreementHistoryT` s LEFT JOIN `wa_p04_recovery`.`UserAgreementHistoryT` c ON c.`UserAgreementHistoryID` = s.`UserAgreementHistoryID`
        WHERE c.`UserAgreementHistoryID` IS NULL OR NOT ((BINARY c.`UserAgreementHistoryID` <=> BINARY (s.`UserAgreementHistoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AgreementType` <=> BINARY (s.`AgreementType`)) AND
                   (BINARY c.`ConsentTextVersionID` <=> BINARY (s.`ConsentTextVersionID`)) AND
                   (BINARY c.`AcceptedAt` <=> BINARY (s.`AcceptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserSequenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSequenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSequenceT` s LEFT JOIN `wa_p04_recovery`.`UserSequenceT` c ON c.`UserID` = s.`UserID` AND c.`TableName` = s.`TableName`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TableName` <=> BINARY (s.`TableName`)) AND
                   (BINARY c.`NextID` <=> BINARY (s.`NextID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UsersT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UsersT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UsersT` s LEFT JOIN `wa_p04_recovery`.`UsersT` c ON c.`UserID` = s.`UserID`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserName` <=> BINARY (s.`UserName`)) AND
                   (BINARY c.`PasswordHash` <=> BINARY (s.`PasswordHash`)) AND
                   (BINARY c.`Email` <=> BINARY (s.`Email`)) AND
                   (BINARY c.`Phone1` <=> BINARY (s.`Phone1`)) AND
                   (BINARY c.`Phone2` <=> BINARY (s.`Phone2`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSubscriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSubscriptionT` s LEFT JOIN `wa_p04_recovery`.`UserSubscriptionT` c ON c.`UserSubscriptionID` = s.`UserSubscriptionID`
        WHERE c.`UserSubscriptionID` IS NULL OR NOT ((BINARY c.`UserSubscriptionID` <=> BINARY (s.`UserSubscriptionID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`AccessType` <=> BINARY (s.`AccessType`)) AND
                   (BINARY c.`StartDate` <=> BINARY (s.`StartDate`)) AND
                   (BINARY c.`EndDate` <=> BINARY (s.`EndDate`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`)) AND
                   (BINARY c.`ModifiedDate` <=> BINARY (s.`ModifiedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserUsageT` s LEFT JOIN `wa_p04_recovery`.`UserUsageT` c ON c.`UsageID` = s.`UsageID`
        WHERE c.`UsageID` IS NULL OR NOT ((BINARY c.`UsageID` <=> BINARY (s.`UsageID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`EventType` <=> BINARY (s.`EventType`)) AND
                   (BINARY c.`Quantity` <=> BINARY (s.`Quantity`)) AND
                   (BINARY c.`Detail` <=> BINARY (s.`Detail`)) AND
                   (BINARY c.`OccurredAt` <=> BINARY (s.`OccurredAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`WeightActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightActivitiesT` s LEFT JOIN `wa_p04_recovery`.`WeightActivitiesT` c ON c.`WeightActivityID` = s.`WeightActivityID`
        WHERE c.`WeightActivityID` IS NULL OR NOT ((BINARY c.`WeightActivityID` <=> BINARY (s.`WeightActivityID`)) AND
                   (BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`WeightsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: recovery clone count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightsT` s LEFT JOIN `wa_p04_recovery`.`WeightsT` c ON c.`WeightID` = s.`WeightID`
        WHERE c.`WeightID` IS NULL OR NOT ((BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`DateWeight` <=> BINARY (s.`DateWeight`)) AND
                   (BINARY c.`Weight` <=> BINARY (s.`Weight`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserWeightID` <=> BINARY (s.`UserWeightID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: row reconciliation';
    END IF;
    SET @wa_p04_cutover = UTC_TIMESTAMP();
    DELETE FROM `wa_p04_recovery`.`LoginVerificationT`;
    DELETE FROM `wa_p04_recovery`.`FTPrivacyUnlockT`;
    UPDATE `wa_p04_recovery`.`FTContactEmailVerificationT` SET ExpiresAt = LEAST(ExpiresAt,DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) WHERE RespondedAt IS NULL;
    UPDATE `wa_p04_recovery`.`FTNetworkVerificationT` SET ExpiresAt = LEAST(ExpiresAt,DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) WHERE RespondedAt IS NULL;
    UPDATE `wa_p04_recovery`.`FTPrivacyRequestT` SET ExpiresAt = LEAST(ExpiresAt,DATE_SUB(@wa_p04_cutover, INTERVAL 1 SECOND)) WHERE RespondedAt IS NULL;
    UPDATE `wa_p04_recovery`.`TNNARefreshTokenT` SET RevokedAt = @wa_p04_cutover WHERE RevokedAt IS NULL;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`ActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ActivitiesT` s LEFT JOIN `wa_p04_recovery`.`ActivitiesT` c ON c.`ActivityID` = s.`ActivityID`
        WHERE c.`ActivityID` IS NULL OR NOT ((BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`Activity` <=> BINARY (s.`Activity`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserActivityID` <=> BINARY (s.`UserActivityID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`AdminSubscriptionGrantT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`AdminSubscriptionGrantT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminSubscriptionGrantT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`AdminSubscriptionGrantT` s LEFT JOIN `wa_p04_recovery`.`AdminSubscriptionGrantT` c ON c.`AdminSubscriptionGrantID` = s.`AdminSubscriptionGrantID`
        WHERE c.`AdminSubscriptionGrantID` IS NULL OR NOT ((BINARY c.`AdminSubscriptionGrantID` <=> BINARY (s.`AdminSubscriptionGrantID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`GrantStartDate` <=> BINARY (s.`GrantStartDate`)) AND
                   (BINARY c.`GrantEndDate` <=> BINARY (s.`GrantEndDate`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`GrantedByUserID` <=> BINARY (s.`GrantedByUserID`)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`)) AND
                   (BINARY c.`ModifiedDate` <=> BINARY (s.`ModifiedDate`)) AND
                   (BINARY c.`ModifiedByUserID` <=> BINARY (s.`ModifiedByUserID`)) AND
                   (BINARY c.`RevokedDate` <=> BINARY (s.`RevokedDate`)) AND
                   (BINARY c.`RevokedByUserID` <=> BINARY (s.`RevokedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AdminSubscriptionGrantT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`AppT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`AppT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`AppT` s LEFT JOIN `wa_p04_recovery`.`AppT` c ON c.`AppID` = s.`AppID`
        WHERE c.`AppID` IS NULL OR NOT ((BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`AppKey` <=> BINARY (s.`AppKey`)) AND
                   (BINARY c.`AppName` <=> BINARY (s.`AppName`)) AND
                   (BINARY c.`MinimumPlanID` <=> BINARY (s.`MinimumPlanID`)) AND
                   (BINARY c.`CostCategory` <=> BINARY (s.`CostCategory`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`DevelopmentAvailable` <=> BINARY (s.`DevelopmentAvailable`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AppT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetCardT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetCardT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetCardT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetCardT` s LEFT JOIN `wa_p04_recovery`.`BudgetCardT` c ON c.`CardID` = s.`CardID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetDescriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetDescriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetDescriptionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetDescriptionT` s LEFT JOIN `wa_p04_recovery`.`BudgetDescriptionT` c ON c.`DescriptionID` = s.`DescriptionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetEstimateAllowanceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetEstimateAllowanceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetEstimateAllowanceT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetEstimateAllowanceT` s LEFT JOIN `wa_p04_recovery`.`BudgetEstimateAllowanceT` c ON c.`EstimateID` = s.`EstimateID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetInT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetInT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetInT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetInT` s LEFT JOIN `wa_p04_recovery`.`BudgetInT` c ON c.`InID` = s.`InID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetLeaseRentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLeaseRentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLeaseRentT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLeaseRentT` s LEFT JOIN `wa_p04_recovery`.`BudgetLeaseRentT` c ON c.`LeaseRentID` = s.`LeaseRentID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetLoanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetLoanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetLoanT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetLoanT` s LEFT JOIN `wa_p04_recovery`.`BudgetLoanT` c ON c.`LoanID` = s.`LoanID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetMyInvestmentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyInvestmentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyInvestmentT` s LEFT JOIN `wa_p04_recovery`.`BudgetMyInvestmentT` c ON c.`InvestmentID` = s.`InvestmentID`
        WHERE c.`InvestmentID` IS NULL OR NOT ((BINARY c.`InvestmentID` <=> BINARY (s.`InvestmentID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserInvestmentID` <=> BINARY (s.`UserInvestmentID`)) AND
                   (BINARY c.`Account` <=> BINARY (s.`Account`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyInvestmentT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetMyMoneyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetMyMoneyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetMyMoneyT` s LEFT JOIN `wa_p04_recovery`.`BudgetMyMoneyT` c ON c.`MoneyID` = s.`MoneyID`
        WHERE c.`MoneyID` IS NULL OR NOT ((BINARY c.`MoneyID` <=> BINARY (s.`MoneyID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserMoneyID` <=> BINARY (s.`UserMoneyID`)) AND
                   (BINARY c.`AccountPocket` <=> BINARY (s.`AccountPocket`)) AND
                   (BINARY c.`BalanceCurrent` <=> BINARY (s.`BalanceCurrent`)) AND
                   (BINARY c.`CreatedAt` <=> BINARY (s.`CreatedAt`)) AND
                   (BINARY c.`UpdatedAt` <=> BINARY (s.`UpdatedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetMyMoneyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetOutT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetOutT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetOutT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetOutT` s LEFT JOIN `wa_p04_recovery`.`BudgetOutT` c ON c.`OutID` = s.`OutID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceMonthlyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceMonthlyDayT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceMonthlyDayT` c ON c.`RecurrenceMonthlyDayID` = s.`RecurrenceMonthlyDayID`
        WHERE c.`RecurrenceMonthlyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceMonthlyDayID` <=> BINARY (s.`RecurrenceMonthlyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfMonth` <=> BINARY (s.`DayOfMonth`)) AND
                   (BINARY c.`IsLastDay` <=> BINARY (s.`IsLastDay`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceMonthlyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceT` c ON c.`RecurrenceID` = s.`RecurrenceID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetRecurrenceWeeklyDayT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetRecurrenceWeeklyDayT` s LEFT JOIN `wa_p04_recovery`.`BudgetRecurrenceWeeklyDayT` c ON c.`RecurrenceWeeklyDayID` = s.`RecurrenceWeeklyDayID`
        WHERE c.`RecurrenceWeeklyDayID` IS NULL OR NOT ((BINARY c.`RecurrenceWeeklyDayID` <=> BINARY (s.`RecurrenceWeeklyDayID`)) AND
                   (BINARY c.`RecurrenceID` <=> BINARY (s.`RecurrenceID`)) AND
                   (BINARY c.`DayOfWeek` <=> BINARY (s.`DayOfWeek`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetRecurrenceWeeklyDayT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`BudgetSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`BudgetSubscriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BudgetSubscriptionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`BudgetSubscriptionT` s LEFT JOIN `wa_p04_recovery`.`BudgetSubscriptionT` c ON c.`SubscriptionID` = s.`SubscriptionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`ConsentTextVersionsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`ConsentTextVersionsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ConsentTextVersionsT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`ConsentTextVersionsT` s LEFT JOIN `wa_p04_recovery`.`ConsentTextVersionsT` c ON c.`ConsentTextVersionID` = s.`ConsentTextVersionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfActivityT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfActivityT` s LEFT JOIN `wa_p04_recovery`.`etfActivityT` c ON c.`etfActivityID` = s.`etfActivityID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfCategoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfCategoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfCategoryT` s LEFT JOIN `wa_p04_recovery`.`etfCategoryT` c ON c.`etfCategoryID` = s.`etfCategoryID`
        WHERE c.`etfCategoryID` IS NULL OR NOT ((BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`category` <=> BINARY (s.`category`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfCategoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`etfSymbolT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`etfSymbolT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`etfSymbolT` s LEFT JOIN `wa_p04_recovery`.`etfSymbolT` c ON c.`etfSymbolID` = s.`etfSymbolID`
        WHERE c.`etfSymbolID` IS NULL OR NOT ((BINARY c.`etfSymbolID` <=> BINARY (s.`etfSymbolID`)) AND
                   (BINARY c.`symbol` <=> BINARY (s.`symbol`)) AND
                   (BINARY c.`name` <=> BINARY (s.`name`)) AND
                   (BINARY c.`etfCategoryID` <=> BINARY (s.`etfCategoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`listDate` <=> BINARY (s.`listDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'etfSymbolT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FamilyTreeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FamilyTreeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FamilyTreeT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FamilyTreeT` s LEFT JOIN `wa_p04_recovery`.`FamilyTreeT` c ON c.`FamilyTreeID` = s.`FamilyTreeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTContactEmailVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactEmailVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactEmailVerificationT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactEmailVerificationT` s LEFT JOIN `wa_p04_recovery`.`FTContactEmailVerificationT` c ON c.`VerificationID` = s.`VerificationID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTContactT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTContactT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTContactT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTContactT` s LEFT JOIN `wa_p04_recovery`.`FTContactT` c ON c.`ContactID` = s.`ContactID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTEventPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventPersonT` s LEFT JOIN `wa_p04_recovery`.`FTEventPersonT` c ON c.`EventPersonID` = s.`EventPersonID`
        WHERE c.`EventPersonID` IS NULL OR NOT ((BINARY c.`EventPersonID` <=> BINARY (s.`EventPersonID`)) AND
                   (BINARY c.`EventID` <=> BINARY (s.`EventID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`PersonRole` <=> BINARY (s.`PersonRole`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventPersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTEventT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTEventT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTEventT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTEventT` s LEFT JOIN `wa_p04_recovery`.`FTEventT` c ON c.`EventID` = s.`EventID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreeActivityT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeActivityT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeActivityT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeActivityT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreeActivityT` c ON c.`ActivityID` = s.`ActivityID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreePersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreePersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreePersonT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreePersonT` c ON c.`FamilyTreePersonID` = s.`FamilyTreePersonID`
        WHERE c.`FamilyTreePersonID` IS NULL OR NOT ((BINARY c.`FamilyTreePersonID` <=> BINARY (s.`FamilyTreePersonID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`OriginFamilyTreeID` <=> BINARY (s.`OriginFamilyTreeID`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`)) AND
                   (BINARY c.`AddedAt` <=> BINARY (s.`AddedAt`)) AND
                   (BINARY c.`Notes` <=> BINARY (s.`Notes`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreePersonT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTFamilyTreeUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTFamilyTreeUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTFamilyTreeUserT` s LEFT JOIN `wa_p04_recovery`.`FTFamilyTreeUserT` c ON c.`FamilyTreeUserID` = s.`FamilyTreeUserID`
        WHERE c.`FamilyTreeUserID` IS NULL OR NOT ((BINARY c.`FamilyTreeUserID` <=> BINARY (s.`FamilyTreeUserID`)) AND
                   (BINARY c.`FamilyTreeID` <=> BINARY (s.`FamilyTreeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`JoinedAt` <=> BINARY (s.`JoinedAt`)) AND
                   (BINARY c.`LastActivityAt` <=> BINARY (s.`LastActivityAt`)) AND
                   (BINARY c.`IsActive` <=> BINARY (s.`IsActive`)) AND
                   (BINARY c.`AddedByUserID` <=> BINARY (s.`AddedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTFamilyTreeUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTImageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTImageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTImageT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTImageT` s LEFT JOIN `wa_p04_recovery`.`FTImageT` c ON c.`ImageID` = s.`ImageID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNetworkT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkT` s LEFT JOIN `wa_p04_recovery`.`FTNetworkT` c ON c.`NetworkID` = s.`NetworkID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNetworkVerificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNetworkVerificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNetworkVerificationT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNetworkVerificationT` s LEFT JOIN `wa_p04_recovery`.`FTNetworkVerificationT` c ON c.`NetworkVerificationID` = s.`NetworkVerificationID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTNotificationT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTNotificationT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTNotificationT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTNotificationT` s LEFT JOIN `wa_p04_recovery`.`FTNotificationT` c ON c.`NotificationID` = s.`NotificationID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTParentT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTParentT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTParentT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTParentT` s LEFT JOIN `wa_p04_recovery`.`FTParentT` c ON c.`ParentRelationshipID` = s.`ParentRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPartnerT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPartnerT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPartnerT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPartnerT` s LEFT JOIN `wa_p04_recovery`.`FTPartnerT` c ON c.`PartnerRelationshipID` = s.`PartnerRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonMergeT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonMergeT` s LEFT JOIN `wa_p04_recovery`.`FTPersonMergeT` c ON c.`PersonMergeID` = s.`PersonMergeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonPrivacyT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonPrivacyT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonPrivacyT` s LEFT JOIN `wa_p04_recovery`.`FTPersonPrivacyT` c ON c.`PersonID` = s.`PersonID`
        WHERE c.`PersonID` IS NULL OR NOT ((BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`IsPrivate` <=> BINARY (s.`IsPrivate`)) AND
                   (BINARY c.`KeyCode` <=> BINARY (s.`KeyCode`)) AND
                   (BINARY c.`VerifiedAt` <=> BINARY (s.`VerifiedAt`)) AND
                   (BINARY c.`UpdatedByUserID` <=> BINARY (s.`UpdatedByUserID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonPrivacyT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPersonT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPersonT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPersonT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPersonT` s LEFT JOIN `wa_p04_recovery`.`FTPersonT` c ON c.`PersonID` = s.`PersonID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPetT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPetT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPetT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPetT` s LEFT JOIN `wa_p04_recovery`.`FTPetT` c ON c.`PetID` = s.`PetID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyAttemptT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyAttemptT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyAttemptT` s LEFT JOIN `wa_p04_recovery`.`FTPrivacyAttemptT` c ON c.`AttemptID` = s.`AttemptID`
        WHERE c.`AttemptID` IS NULL OR NOT ((BINARY c.`AttemptID` <=> BINARY (s.`AttemptID`)) AND
                   (BINARY c.`PersonID` <=> BINARY (s.`PersonID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`IsCorrect` <=> BINARY (s.`IsCorrect`)) AND
                   (BINARY c.`AttemptedAt` <=> BINARY (s.`AttemptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyAttemptT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyRequestT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTPrivacyRequestT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyRequestT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTPrivacyRequestT` s LEFT JOIN `wa_p04_recovery`.`FTPrivacyRequestT` c ON c.`RequestID` = s.`RequestID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTPrivacyUnlockT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTPrivacyUnlockT: recovery expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTRecordArchiveT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTRecordArchiveT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTRecordArchiveT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTRecordArchiveT` s LEFT JOIN `wa_p04_recovery`.`FTRecordArchiveT` c ON c.`ArchiveID` = s.`ArchiveID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTSiblingT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTSiblingT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTSiblingT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTSiblingT` s LEFT JOIN `wa_p04_recovery`.`FTSiblingT` c ON c.`SiblingRelationshipID` = s.`SiblingRelationshipID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`FTTreeMergeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`FTTreeMergeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FTTreeMergeT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`FTTreeMergeT` s LEFT JOIN `wa_p04_recovery`.`FTTreeMergeT` c ON c.`TreeMergeID` = s.`TreeMergeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`InterestEarnedT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`InterestEarnedT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'InterestEarnedT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`InterestEarnedT` s LEFT JOIN `wa_p04_recovery`.`InterestEarnedT` c ON c.`IntErndID` = s.`IntErndID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`LoginVerificationT`) = 0),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LoginVerificationT: recovery expected empty';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationConsentHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationConsentHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationConsentHistoryT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationConsentHistoryT` s LEFT JOIN `wa_p04_recovery`.`NotificationConsentHistoryT` c ON c.`NotificationConsentHistoryID` = s.`NotificationConsentHistoryID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationHistoryT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationHistoryT` s LEFT JOIN `wa_p04_recovery`.`NotificationHistoryT` c ON c.`NotificationHistoryID` = s.`NotificationHistoryID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationPreferencesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationPreferencesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationPreferencesT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationPreferencesT` s LEFT JOIN `wa_p04_recovery`.`NotificationPreferencesT` c ON c.`NotificationPreferenceID` = s.`NotificationPreferenceID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`NotificationSuppressionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`NotificationSuppressionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NotificationSuppressionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`NotificationSuppressionT` s LEFT JOIN `wa_p04_recovery`.`NotificationSuppressionT` c ON c.`NotificationSuppressionID` = s.`NotificationSuppressionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`PromoCodeT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoCodeT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoCodeT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoCodeT` s LEFT JOIN `wa_p04_recovery`.`PromoCodeT` c ON c.`PromoCodeID` = s.`PromoCodeID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`PromoRedemptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`PromoRedemptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`PromoRedemptionT` s LEFT JOIN `wa_p04_recovery`.`PromoRedemptionT` c ON c.`PromoRedemptionID` = s.`PromoRedemptionID`
        WHERE c.`PromoRedemptionID` IS NULL OR NOT ((BINARY c.`PromoRedemptionID` <=> BINARY (s.`PromoRedemptionID`)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`RedeemedDate` <=> BINARY (s.`RedeemedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PromoRedemptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`SubscriptionPlanT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SubscriptionPlanT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SubscriptionPlanT` s LEFT JOIN `wa_p04_recovery`.`SubscriptionPlanT` c ON c.`PlanID` = s.`PlanID`
        WHERE c.`PlanID` IS NULL OR NOT ((BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`PlanName` <=> BINARY (s.`PlanName`)) AND
                   (BINARY c.`PlanLevel` <=> BINARY (s.`PlanLevel`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SubscriptionPlanT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`SystemSettingsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`SystemSettingsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`SystemSettingsT` s LEFT JOIN `wa_p04_recovery`.`SystemSettingsT` c ON c.`SettingKey` = s.`SettingKey`
        WHERE c.`SettingKey` IS NULL OR NOT ((BINARY c.`SettingKey` <=> BINARY (s.`SettingKey`)) AND
                   (BINARY c.`SettingValue` <=> BINARY (s.`SettingValue`)) AND
                   (BINARY c.`Description` <=> BINARY (s.`Description`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SystemSettingsT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNADeviceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNADeviceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNADeviceT` s LEFT JOIN `wa_p04_recovery`.`TNNADeviceT` c ON c.`DeviceID` = s.`DeviceID`
        WHERE c.`DeviceID` IS NULL OR NOT ((BINARY c.`DeviceID` <=> BINARY (s.`DeviceID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Platform` <=> BINARY (s.`Platform`)) AND
                   (BINARY c.`AppVersion` <=> BINARY (s.`AppVersion`)) AND
                   (BINARY c.`VersionCode` <=> BINARY (s.`VersionCode`)) AND
                   (BINARY c.`FirstSeenAt` <=> BINARY (s.`FirstSeenAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNADeviceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNARefreshTokenT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNARefreshTokenT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNARefreshTokenT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNARefreshTokenT` s LEFT JOIN `wa_p04_recovery`.`TNNARefreshTokenT` c ON c.`RefreshTokenID` = s.`RefreshTokenID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNAUserT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAUserT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAUserT` s LEFT JOIN `wa_p04_recovery`.`TNNAUserT` c ON c.`TNNAUserID` = s.`TNNAUserID`
        WHERE c.`TNNAUserID` IS NULL OR NOT ((BINARY c.`TNNAUserID` <=> BINARY (s.`TNNAUserID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UpdateEmailOptIn` <=> BINARY (s.`UpdateEmailOptIn`)) AND
                   (BINARY c.`FirstRegisteredAt` <=> BINARY (s.`FirstRegisteredAt`)) AND
                   (BINARY c.`LastSeenAt` <=> BINARY (s.`LastSeenAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAUserT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TNNAVersionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TNNAVersionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TNNAVersionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TNNAVersionT` s LEFT JOIN `wa_p04_recovery`.`TNNAVersionT` c ON c.`TNNAVersionID` = s.`TNNAVersionID`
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
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`TrackUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`TrackUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`TrackUsageT` s LEFT JOIN `wa_p04_recovery`.`TrackUsageT` c ON c.`ID` = s.`ID`
        WHERE c.`ID` IS NULL OR NOT ((BINARY c.`ID` <=> BINARY (s.`ID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`Page` <=> BINARY (s.`Page`)) AND
                   (BINARY c.`Action` <=> BINARY (s.`Action`)) AND
                   (BINARY c.`Duration` <=> BINARY (s.`Duration`)) AND
                   (BINARY c.`Timestamp` <=> BINARY (s.`Timestamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TrackUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserAgreementHistoryT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserAgreementHistoryT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserAgreementHistoryT` s LEFT JOIN `wa_p04_recovery`.`UserAgreementHistoryT` c ON c.`UserAgreementHistoryID` = s.`UserAgreementHistoryID`
        WHERE c.`UserAgreementHistoryID` IS NULL OR NOT ((BINARY c.`UserAgreementHistoryID` <=> BINARY (s.`UserAgreementHistoryID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AgreementType` <=> BINARY (s.`AgreementType`)) AND
                   (BINARY c.`ConsentTextVersionID` <=> BINARY (s.`ConsentTextVersionID`)) AND
                   (BINARY c.`AcceptedAt` <=> BINARY (s.`AcceptedAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserAgreementHistoryT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserSequenceT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSequenceT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSequenceT` s LEFT JOIN `wa_p04_recovery`.`UserSequenceT` c ON c.`UserID` = s.`UserID` AND c.`TableName` = s.`TableName`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TableName` <=> BINARY (s.`TableName`)) AND
                   (BINARY c.`NextID` <=> BINARY (s.`NextID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSequenceT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UsersT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UsersT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UsersT` s LEFT JOIN `wa_p04_recovery`.`UsersT` c ON c.`UserID` = s.`UserID`
        WHERE c.`UserID` IS NULL OR NOT ((BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`UserName` <=> BINARY (s.`UserName`)) AND
                   (BINARY c.`PasswordHash` <=> BINARY (s.`PasswordHash`)) AND
                   (BINARY c.`Email` <=> BINARY (s.`Email`)) AND
                   (BINARY c.`Phone1` <=> BINARY (s.`Phone1`)) AND
                   (BINARY c.`Phone2` <=> BINARY (s.`Phone2`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UsersT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserSubscriptionT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserSubscriptionT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserSubscriptionT` s LEFT JOIN `wa_p04_recovery`.`UserSubscriptionT` c ON c.`UserSubscriptionID` = s.`UserSubscriptionID`
        WHERE c.`UserSubscriptionID` IS NULL OR NOT ((BINARY c.`UserSubscriptionID` <=> BINARY (s.`UserSubscriptionID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`PlanID` <=> BINARY (s.`PlanID`)) AND
                   (BINARY c.`AccessType` <=> BINARY (s.`AccessType`)) AND
                   (BINARY c.`StartDate` <=> BINARY (s.`StartDate`)) AND
                   (BINARY c.`EndDate` <=> BINARY (s.`EndDate`)) AND
                   (BINARY c.`Active` <=> BINARY (s.`Active`)) AND
                   (BINARY c.`PromoCodeID` <=> BINARY (s.`PromoCodeID`)) AND
                   (BINARY c.`CreatedDate` <=> BINARY (s.`CreatedDate`)) AND
                   (BINARY c.`ModifiedDate` <=> BINARY (s.`ModifiedDate`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserSubscriptionT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`UserUsageT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`UserUsageT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`UserUsageT` s LEFT JOIN `wa_p04_recovery`.`UserUsageT` c ON c.`UsageID` = s.`UsageID`
        WHERE c.`UsageID` IS NULL OR NOT ((BINARY c.`UsageID` <=> BINARY (s.`UsageID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`AppID` <=> BINARY (s.`AppID`)) AND
                   (BINARY c.`EventType` <=> BINARY (s.`EventType`)) AND
                   (BINARY c.`Quantity` <=> BINARY (s.`Quantity`)) AND
                   (BINARY c.`Detail` <=> BINARY (s.`Detail`)) AND
                   (BINARY c.`OccurredAt` <=> BINARY (s.`OccurredAt`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UserUsageT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`WeightActivitiesT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightActivitiesT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightActivitiesT` s LEFT JOIN `wa_p04_recovery`.`WeightActivitiesT` c ON c.`WeightActivityID` = s.`WeightActivityID`
        WHERE c.`WeightActivityID` IS NULL OR NOT ((BINARY c.`WeightActivityID` <=> BINARY (s.`WeightActivityID`)) AND
                   (BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`ActivityID` <=> BINARY (s.`ActivityID`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightActivitiesT: row reconciliation';
    END IF;
    IF NOT (COALESCE(((SELECT COUNT(*) FROM `wa_p04_recovery`.`WeightsT`) = (SELECT COUNT(*) FROM `wa_p04_source`.`WeightsT`)),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: recovery row count';
    END IF;
    IF NOT (COALESCE((NOT EXISTS (SELECT 1 FROM `wa_p04_source`.`WeightsT` s LEFT JOIN `wa_p04_recovery`.`WeightsT` c ON c.`WeightID` = s.`WeightID`
        WHERE c.`WeightID` IS NULL OR NOT ((BINARY c.`WeightID` <=> BINARY (s.`WeightID`)) AND
                   (BINARY c.`DateWeight` <=> BINARY (s.`DateWeight`)) AND
                   (BINARY c.`Weight` <=> BINARY (s.`Weight`)) AND
                   (BINARY c.`UserID` <=> BINARY (s.`UserID`)) AND
                   (BINARY c.`TimeStamp` <=> BINARY (s.`TimeStamp`)) AND
                   (BINARY c.`UserWeightID` <=> BINARY (s.`UserWeightID`))))),0)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WeightsT: row reconciliation';
    END IF;
    COMMIT;
    SELECT 'PASS_PREWRITE_RECOVERY_DATA' AS Result, @wa_p04_cutover AS CutoverUTC;
END//
DELIMITER ;
