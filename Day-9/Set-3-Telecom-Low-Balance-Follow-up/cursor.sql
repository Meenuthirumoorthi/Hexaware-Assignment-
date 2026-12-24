/*
Assumed tables:
Subscribers(SubscriberID, AccountType, Balance)
NotificationLog(NotificationID identity, SubscriberID, MessageText, CreatedAt, IsRead)
*/
IF OBJECT_ID('dbo.NotificationLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.NotificationLog
    (
        NotificationID INT IDENTITY(1,1) PRIMARY KEY,
        SubscriberID INT NOT NULL,
        MessageText NVARCHAR(250) NOT NULL,
        CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        IsRead BIT NOT NULL DEFAULT 0
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_InsertLowBalanceNotifications_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @SubscriberID INT, @Balance DECIMAL(12,2);

    DECLARE subscriber_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT SubscriberID, Balance
        FROM dbo.Subscribers
        WHERE AccountType = 'Prepaid' AND Balance < 50;

    OPEN subscriber_cursor;
    FETCH NEXT FROM subscriber_cursor INTO @SubscriberID, @Balance;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT dbo.NotificationLog(SubscriberID, MessageText)
        VALUES (@SubscriberID,
                CONCAT('Low balance alert. Current balance: ', CONVERT(VARCHAR(30), @Balance)));

        FETCH NEXT FROM subscriber_cursor INTO @SubscriberID, @Balance;
    END;

    CLOSE subscriber_cursor;
    DEALLOCATE subscriber_cursor;
END;
GO

-- Set-based version. Run separately from the cursor test to avoid duplicate test rows.
INSERT dbo.NotificationLog(SubscriberID, MessageText)
SELECT SubscriberID,
       CONCAT('Low balance alert. Current balance: ', CONVERT(VARCHAR(30), Balance))
FROM dbo.Subscribers
WHERE AccountType = 'Prepaid'
  AND Balance < 50;
GO

/* Timing comparison template:
   1. Clear only test notifications before each run.
   2. Execute cursor procedure and record elapsed time.
   3. Clear test notifications again.
   4. Execute the set-based INSERT...SELECT and record elapsed time.
   Use the same data, indexes, and server load for both tests.
*/
