/*
Assumed tables:
Policies(PolicyID, CustomerID, AgentID, DueDate, Status, Premium, NoClaimYears)
Claims(ClaimID, PolicyID, ClaimStatus)
PolicyAudit(AuditID identity, PolicyID, ActionName, OldPremium, NewPremium, ActionDate)
*/
IF OBJECT_ID('dbo.PolicyAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PolicyAudit
    (
        AuditID INT IDENTITY(1,1) PRIMARY KEY,
        PolicyID INT NOT NULL,
        ActionName NVARCHAR(50) NOT NULL,
        OldPremium DECIMAL(12,2) NULL,
        NewPremium DECIMAL(12,2) NULL,
        ActionDate DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyID INT,
    @BasePremium DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @BasePremium <= 0 THROW 50101, 'Base premium must be positive.', 1;
        BEGIN TRANSACTION;

        DECLARE @Status NVARCHAR(30), @NoClaimYears INT,
                @OldPremium DECIMAL(12,2), @NewPremium DECIMAL(12,2);

        SELECT @Status = Status, @NoClaimYears = NoClaimYears, @OldPremium = Premium
        FROM dbo.Policies WITH (UPDLOCK, HOLDLOCK)
        WHERE PolicyID = @PolicyID;

        IF @Status IS NULL THROW 50102, 'Policy not found.', 1;
        IF @Status <> 'Active' THROW 50103, 'Only active policies can be renewed.', 1;

        IF EXISTS
        (
            SELECT 1 FROM dbo.Claims
            WHERE PolicyID = @PolicyID AND ClaimStatus = 'Pending'
        )
            THROW 50104, 'Policy has a pending claim and cannot be renewed.', 1;

        SET @NewPremium =
            @BasePremium * (1 - CASE WHEN ISNULL(@NoClaimYears, 0) >= 1 THEN 0.10 ELSE 0 END);

        UPDATE dbo.Policies
        SET Premium = @NewPremium,
            DueDate = DATEADD(YEAR, 1, DueDate)
        WHERE PolicyID = @PolicyID;

        INSERT dbo.PolicyAudit(PolicyID, ActionName, OldPremium, NewPremium)
        VALUES (@PolicyID, 'Renewal', @OldPremium, @NewPremium);

        COMMIT TRANSACTION;
        SELECT @PolicyID AS PolicyID, @NewPremium AS RenewedPremium;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount
(
    @BasePremium DECIMAL(12,2),
    @NoClaimYears INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN CONVERT(DECIMAL(12,2),
        @BasePremium * (1 - CASE WHEN ISNULL(@NoClaimYears, 0) >= 1 THEN 0.10 ELSE 0 END));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes(@AgentID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT PolicyID, CustomerID, DueDate, Premium,
           dbo.fn_PremiumWithNoClaimDiscount(Premium, NoClaimYears) AS SuggestedRenewalPremium
    FROM dbo.Policies
    WHERE AgentID = @AgentID
      AND DueDate >= CONVERT(date, SYSDATETIME())
      AND DueDate < DATEADD(DAY, 31, CONVERT(date, SYSDATETIME()))
);
GO

-- Example:
-- EXEC dbo.usp_RenewPolicy @PolicyID=1001, @BasePremium=12000;
-- SELECT dbo.fn_PremiumWithNoClaimDiscount(12000, 2);
-- SELECT * FROM dbo.fn_AgentRenewalQuotes(10);
