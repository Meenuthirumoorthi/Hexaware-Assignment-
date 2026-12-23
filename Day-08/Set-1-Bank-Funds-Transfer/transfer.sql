/*
DELIVERABLE: transfer.sql
Assumed table:
Accounts(Account_ID INT PRIMARY KEY, Balance DECIMAL(12,2), Status VARCHAR(20))

Part A - Normal transfer with validation and TRY/CATCH.
*/
DECLARE @FromAccount INT = 101,
        @ToAccount INT = 102,
        @Amount DECIMAL(12,2) = 1000.00;

BEGIN TRY
    BEGIN TRANSACTION;

    IF @Amount <= 0
        THROW 50001, 'Transfer amount must be positive.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE Account_ID = @FromAccount
          AND Status = 'Active'
          AND Balance >= @Amount
    )
        THROW 50002, 'Source account is inactive, missing, or has insufficient balance.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE Account_ID = @ToAccount
          AND Status = 'Active'
    )
        THROW 50003, 'Destination account is inactive or missing.', 1;

    UPDATE dbo.Accounts
    SET Balance = Balance - @Amount
    WHERE Account_ID = @FromAccount;

    UPDATE dbo.Accounts
    SET Balance = Balance + @Amount
    WHERE Account_ID = @ToAccount;

    IF @@ROWCOUNT <> 1
        THROW 50004, 'Destination credit failed.', 1;

    COMMIT TRANSACTION;
    PRINT 'Transfer committed successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
    THROW;
END CATCH;
GO

/*
Part B - Deliberate failure after debit.
Expected evidence: Balance_Before and Balance_After_Rollback are equal.
Run this section separately in a practice database.
*/
DECLARE @BalanceBefore DECIMAL(12,2);

SELECT @BalanceBefore = Balance
FROM dbo.Accounts
WHERE Account_ID = 101;

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Accounts
    SET Balance = Balance - 1000
    WHERE Account_ID = 101;

    THROW 50010, 'Intentional failure after debit - rollback test.', 1;

    COMMIT TRANSACTION; -- Not reached
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    PRINT 'Expected test failure: ' + ERROR_MESSAGE();
END CATCH;

SELECT
    @BalanceBefore AS Balance_Before,
    Balance AS Balance_After_Rollback,
    CASE WHEN @BalanceBefore = Balance
         THEN 'PASS - rollback restored balance'
         ELSE 'FAIL - balance changed'
    END AS Rollback_Evidence
FROM dbo.Accounts
WHERE Account_ID = 101;
GO

/*
Part C - SAVEPOINT: undo fee posting but keep transfer.
Run separately after confirming both accounts exist and are active.
*/
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Accounts
    SET Balance = Balance - 1000
    WHERE Account_ID = 101
      AND Status = 'Active'
      AND Balance >= 1000;

    IF @@ROWCOUNT <> 1
        THROW 50020, 'Source debit failed.', 1;

    UPDATE dbo.Accounts
    SET Balance = Balance + 1000
    WHERE Account_ID = 102
      AND Status = 'Active';

    IF @@ROWCOUNT <> 1
        THROW 50021, 'Destination credit failed.', 1;

    SAVE TRANSACTION FeePosting;

    UPDATE dbo.Accounts
    SET Balance = Balance - 50
    WHERE Account_ID = 101;

    ROLLBACK TRANSACTION FeePosting;
    COMMIT TRANSACTION;

    PRINT 'Transfer kept; fee posting rolled back.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
