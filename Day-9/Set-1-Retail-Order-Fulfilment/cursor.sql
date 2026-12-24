/*
Assumed tables:
Orders(OrderID, OrderDate, Status)
OrderFollowUps(FollowUpID identity, OrderID, FollowUpDate, Note)

Create the follow-up table if it does not exist.
*/
IF OBJECT_ID('dbo.OrderFollowUps', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderFollowUps
    (
        FollowUpID INT IDENTITY(1,1) PRIMARY KEY,
        OrderID INT NOT NULL,
        FollowUpDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        Note NVARCHAR(200) NOT NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FollowUpOldPendingOrders_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @OrderID INT;

    DECLARE order_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT OrderID
        FROM dbo.Orders
        WHERE Status = 'Pending'
          AND OrderDate < DATEADD(DAY, -3, SYSDATETIME());

    OPEN order_cursor;
    FETCH NEXT FROM order_cursor INTO @OrderID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT dbo.OrderFollowUps(OrderID, Note)
        VALUES (@OrderID, 'Follow-up required: pending for more than three days.');

        FETCH NEXT FROM order_cursor INTO @OrderID;
    END;

    CLOSE order_cursor;
    DEALLOCATE order_cursor;
END;
GO

-- Set-based rewrite: one INSERT handles all qualifying orders.
INSERT dbo.OrderFollowUps(OrderID, Note)
SELECT o.OrderID, 'Follow-up required: pending for more than three days.'
FROM dbo.Orders AS o
WHERE o.Status = 'Pending'
  AND o.OrderDate < DATEADD(DAY, -3, SYSDATETIME())
  AND NOT EXISTS
      (SELECT 1 FROM dbo.OrderFollowUps AS f
       WHERE f.OrderID = o.OrderID
         AND f.Note = 'Follow-up required: pending for more than three days.');
GO
