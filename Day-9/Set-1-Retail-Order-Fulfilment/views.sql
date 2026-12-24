/*
Assumed tables:
Orders(OrderID, CustomerID, OrderDate, Status)
OrderLines(OrderLineID, OrderID, ProductID, Quantity, UnitPrice)
Products(ProductID, ProductName, CostPrice, SupplierID, StockQty, ReorderLevel)

Run in the database containing these tables.
*/
CREATE OR ALTER VIEW dbo.vw_order_summary
AS
SELECT o.OrderID, o.CustomerID, o.OrderDate, o.Status,
       SUM(ol.Quantity * ol.UnitPrice) AS OrderValue
FROM dbo.Orders AS o
LEFT JOIN dbo.OrderLines AS ol ON ol.OrderID = o.OrderID
GROUP BY o.OrderID, o.CustomerID, o.OrderDate, o.Status;
GO

CREATE OR ALTER VIEW dbo.vw_low_stock
AS
SELECT ProductID, ProductName, StockQty, ReorderLevel
FROM dbo.Products
WHERE StockQty <= ReorderLevel;
GO

/* Updatable view: only products with stock below their reorder level.
   WITH CHECK OPTION prevents updates that make a row no longer qualify. */
CREATE OR ALTER VIEW dbo.vw_products_requiring_reorder
AS
SELECT ProductID, ProductName, StockQty, ReorderLevel
FROM dbo.Products
WHERE StockQty <= ReorderLevel
WITH CHECK OPTION;
GO

-- Example: this update is allowed only if StockQty remains <= ReorderLevel.
-- UPDATE dbo.vw_products_requiring_reorder SET StockQty = 4 WHERE ProductID = 101;
