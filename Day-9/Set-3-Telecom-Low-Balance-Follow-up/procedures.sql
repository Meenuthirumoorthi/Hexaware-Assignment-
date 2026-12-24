/*
Assumed tables:
Subscribers(SubscriberID, AccountType, Balance, PlanID, ValidUntil)
Plans(PlanID, PlanName, IsActive, ValidityDays)
Recharges(RechargeID identity, SubscriberID, RechargeDate, Amount, PlanID)
*/
CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberID INT,
    @Amount DECIMAL(12,2),
    @PlanID INT,
    @NewBalance DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @NewBalance = NULL;

    BEGIN TRY
        IF @Amount <= 0 THROW 50201, 'Recharge amount must be greater than zero.', 1;

        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.Plans WITH (HOLDLOCK)
            WHERE PlanID = @PlanID AND IsActive = 1
        )
            THROW 50202, 'Plan does not exist or is inactive.', 1;

        DECLARE @AccountType NVARCHAR(20), @ValidityDays INT;
        SELECT @AccountType = AccountType, @NewBalance = Balance
        FROM dbo.Subscribers WITH (UPDLOCK, HOLDLOCK)
        WHERE SubscriberID = @SubscriberID;

        IF @AccountType IS NULL THROW 50203, 'Subscriber not found.', 1;
        IF @AccountType <> 'Prepaid' THROW 50204, 'Recharge is allowed only for prepaid subscribers.', 1;

        SELECT @ValidityDays = ValidityDays
        FROM dbo.Plans
        WHERE PlanID = @PlanID AND IsActive = 1;

        UPDATE dbo.Subscribers
        SET Balance = Balance + @Amount,
            PlanID = @PlanID,
            ValidUntil = DATEADD(DAY, @ValidityDays, CONVERT(date, SYSDATETIME()))
        WHERE SubscriberID = @SubscriberID;

        SELECT @NewBalance = Balance
        FROM dbo.Subscribers
        WHERE SubscriberID = @SubscriberID;

        INSERT dbo.Recharges(SubscriberID, RechargeDate, Amount, PlanID)
        VALUES (@SubscriberID, SYSDATETIME(), @Amount, @PlanID);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @NewBalance = NULL;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft(@ValidUntil DATE)
RETURNS INT
AS
BEGIN
    RETURN CASE
        WHEN @ValidUntil IS NULL THEN NULL
        WHEN DATEDIFF(DAY, CONVERT(date, SYSDATETIME()), @ValidUntil) < 0 THEN 0
        ELSE DATEDIFF(DAY, CONVERT(date, SYSDATETIME()), @ValidUntil)
    END;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges(@SubscriberID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5) RechargeID, SubscriberID, RechargeDate, Amount, PlanID
    FROM dbo.Recharges
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC, RechargeID DESC
);
GO

-- Examples:
-- DECLARE @Balance DECIMAL(12,2);
-- EXEC dbo.usp_Recharge @SubscriberID=501, @Amount=199, @PlanID=2, @NewBalance=@Balance OUTPUT;
-- SELECT @Balance AS NewBalance;
-- SELECT dbo.fn_ValidityDaysLeft('2027-01-31') AS DaysLeft;
-- SELECT * FROM dbo.fn_LastFiveRecharges(501);
