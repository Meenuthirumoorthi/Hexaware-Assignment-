/*
Assumed tables:
Policies(PolicyID, DueDate, Status, Premium)
PolicyStatusLog(LogID identity, PolicyID, OldStatus, NewStatus, LoggedAt)
*/
IF OBJECT_ID('dbo.PolicyStatusLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PolicyStatusLog
    (
        LogID INT IDENTITY(1,1) PRIMARY KEY,
        PolicyID INT NOT NULL,
        OldStatus NVARCHAR(30) NOT NULL,
        NewStatus NVARCHAR(30) NOT NULL,
        LoggedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LapsePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @PolicyID INT, @OldStatus NVARCHAR(30);

    DECLARE policy_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT PolicyID, Status
        FROM dbo.Policies
        WHERE DueDate < CONVERT(date, SYSDATETIME())
          AND Status = 'Active';

    OPEN policy_cursor;
    FETCH NEXT FROM policy_cursor INTO @PolicyID, @OldStatus;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Policies SET Status = 'Lapsed' WHERE PolicyID = @PolicyID;
        INSERT dbo.PolicyStatusLog(PolicyID, OldStatus, NewStatus)
        VALUES (@PolicyID, @OldStatus, 'Lapsed');

        FETCH NEXT FROM policy_cursor INTO @PolicyID, @OldStatus;
    END;

    CLOSE policy_cursor;
    DEALLOCATE policy_cursor;
END;
GO

-- Set-based rewrite: update and log all qualifying policies in one transaction.
BEGIN TRANSACTION;

DECLARE @ChangedPolicies TABLE
(
    PolicyID INT,
    OldStatus NVARCHAR(30),
    NewStatus NVARCHAR(30)
);

UPDATE dbo.Policies
SET Status = 'Lapsed'
OUTPUT inserted.PolicyID, deleted.Status, inserted.Status
INTO @ChangedPolicies(PolicyID, OldStatus, NewStatus)
WHERE DueDate < CONVERT(date, SYSDATETIME())
  AND Status = 'Active';

INSERT dbo.PolicyStatusLog(PolicyID, OldStatus, NewStatus)
SELECT PolicyID, OldStatus, NewStatus
FROM @ChangedPolicies;

COMMIT TRANSACTION;
GO
