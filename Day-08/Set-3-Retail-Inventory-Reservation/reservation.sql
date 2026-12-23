/*
DELIVERABLE: reservation.sql
Assumed tables:
Products(Product_ID INT PRIMARY KEY, Stock INT)
Orders(Order_ID INT IDENTITY PRIMARY KEY, Customer_ID INT, Order_Date DATETIME2)
OrderLines(Order_ID INT, Product_ID INT, Quantity INT, UnitPrice DECIMAL(10,2))
*/
DECLARE @CustomerID INT = 900,
        @ProductID INT = 25,
        @Quantity INT = 3,
        @UnitPrice DECIMAL(10,2) = 250.00,
        @OrderID INT;

BEGIN TRY
    BEGIN TRANSACTION;

    IF @Quantity <= 0
        THROW 50200, 'Quantity must be positive.', 1;

    UPDATE dbo.Products
    SET Stock = Stock - @Quantity
    WHERE Product_ID = @ProductID
      AND Stock >= @Quantity;

    IF @@ROWCOUNT <> 1
        THROW 50201, 'Product not found or insufficient stock.', 1;

    INSERT INTO dbo.Orders(Customer_ID, Order_Date)
    VALUES (@CustomerID, SYSUTCDATETIME());

    SET @OrderID = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.OrderLines(Order_ID, Product_ID, Quantity, UnitPrice)
    VALUES (@OrderID, @ProductID, @Quantity, @UnitPrice);

    COMMIT TRANSACTION;
    PRINT 'Order reserved successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
    THROW;
END CATCH;

/*
Rollback test:
Set @Quantity to a value greater than available stock and run again.
Expected: the stock update affects zero rows, THROW runs, and the transaction
rolls back. No order or order-line record should remain.
Check the Products, Orders and OrderLines tables before and after the test.
*/
