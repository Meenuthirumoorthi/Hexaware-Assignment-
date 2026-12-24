/*
Assumed tables:
Orders(OrderID identity, CustomerID, OrderDate, Status)
OrderLines(OrderLineID identity, OrderID, ProductID, Quantity, UnitPrice)
Products(ProductID, ProductName, SellingPrice, CostPrice, SupplierID, StockQty, ReorderLevel)

The procedure accepts a single product line for a compact demonstration.
*/
CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @OrderNumber INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @OrderNumber = NULL;

    BEGIN TRY
        IF @Quantity <= 0 THROW 50001, 'Quantity must be greater than zero.', 1;

        BEGIN TRANSACTION;

        DECLARE @Stock INT, @Price DECIMAL(12,2);
        SELECT @Stock = StockQty, @Price = SellingPrice
        FROM dbo.Products WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @Stock IS NULL THROW 50002, 'Product was not found.', 1;
        IF @Stock < @Quantity THROW 50003, 'Insufficient stock.', 1;

        IF @Price IS NULL OR @Price <= 0 THROW 50004, 'Product selling price must be greater than zero.', 1;

        INSERT dbo.Orders(CustomerID, OrderDate, Status)
        VALUES (@CustomerID, SYSDATETIME(), 'Pending');

        SET @OrderNumber = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.OrderLines(OrderID, ProductID, Quantity, UnitPrice)
        VALUES (@OrderNumber, @ProductID, @Quantity, @Price);

        UPDATE dbo.Products
        SET StockQty = StockQty - @Quantity
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @OrderNumber = NULL;
        THROW;
    END CATCH
END;
GO

/* Scalar function: returns order total including tax.
   Assumes a fixed tax rate of 18%; change it to the applicable rate. */
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax(@OrderID INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Total DECIMAL(18,2);
    SELECT @Total = SUM(Quantity * UnitPrice) * 1.18
    FROM dbo.OrderLines
    WHERE OrderID = @OrderID;
    RETURN ISNULL(@Total, 0);
END;
GO

/* Inline table-valued function: orders belonging to one customer. */
CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders(@CustomerID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT o.OrderID, o.OrderDate, o.Status,
           SUM(ol.Quantity * ol.UnitPrice) AS Subtotal
    FROM dbo.Orders AS o
    LEFT JOIN dbo.OrderLines AS ol ON ol.OrderID = o.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.Status
);
GO

-- Examples:
-- DECLARE @OrderNo INT;
-- EXEC dbo.usp_PlaceOrder @CustomerID=1, @ProductID=101, @Quantity=2, @OrderNumber=@OrderNo OUTPUT;
-- SELECT @OrderNo AS NewOrderNumber;
-- SELECT dbo.fn_OrderTotalWithTax(1) AS TotalWithTax;
-- SELECT * FROM dbo.fn_CustomerOrders(1);
