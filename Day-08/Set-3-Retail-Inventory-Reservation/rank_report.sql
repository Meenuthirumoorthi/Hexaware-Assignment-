/*
DELIVERABLE: rank_report.sql
This file includes both Task 2 (correlated subquery) and Tasks 3-4
(CTE ranking and month-on-month LAG/LEAD).
Assumed Products(Product_ID, Product_Name, Category_ID, Stock)
OrderLines(Order_ID, Product_ID, Quantity, UnitPrice)
Orders(Order_ID, Order_Date)
*/

-- Task 2: Products with stock below their category average (correlated subquery)
SELECT
    p.Product_ID,
    p.Product_Name,
    p.Category_ID,
    p.Stock
FROM dbo.Products AS p
WHERE p.Stock <
(
    SELECT AVG(CONVERT(DECIMAL(10,2), p2.Stock))
    FROM dbo.Products AS p2
    WHERE p2.Category_ID = p.Category_ID
)
ORDER BY p.Category_ID, p.Stock;
GO

-- Task 3: Top three products by sales in each category using a CTE and ROW_NUMBER
WITH ProductSales AS
(
    SELECT
        p.Category_ID,
        p.Product_ID,
        p.Product_Name,
        SUM(ol.Quantity * ol.UnitPrice) AS TotalSales
    FROM dbo.Products AS p
    INNER JOIN dbo.OrderLines AS ol
        ON ol.Product_ID = p.Product_ID
    GROUP BY p.Category_ID, p.Product_ID, p.Product_Name
),
RankedProducts AS
(
    SELECT *,
        ROW_NUMBER() OVER
          (PARTITION BY Category_ID ORDER BY TotalSales DESC, Product_ID) AS RowNum
    FROM ProductSales
)
SELECT Category_ID, Product_ID, Product_Name, TotalSales, RowNum
FROM RankedProducts
WHERE RowNum <= 3
ORDER BY Category_ID, RowNum;
GO

-- Task 4: Month-on-month sales change using LAG and LEAD
WITH MonthlySales AS
(
    SELECT
        ol.Product_ID,
        DATEFROMPARTS(YEAR(o.Order_Date), MONTH(o.Order_Date), 1) AS SalesMonth,
        SUM(ol.Quantity * ol.UnitPrice) AS MonthlyRevenue
    FROM dbo.Orders AS o
    INNER JOIN dbo.OrderLines AS ol
        ON ol.Order_ID = o.Order_ID
    GROUP BY
        ol.Product_ID,
        DATEFROMPARTS(YEAR(o.Order_Date), MONTH(o.Order_Date), 1)
)
SELECT
    Product_ID,
    SalesMonth,
    MonthlyRevenue,
    LAG(MonthlyRevenue) OVER
      (PARTITION BY Product_ID ORDER BY SalesMonth) AS PreviousMonthRevenue,
    LEAD(MonthlyRevenue) OVER
      (PARTITION BY Product_ID ORDER BY SalesMonth) AS NextMonthRevenue,
    MonthlyRevenue -
      LAG(MonthlyRevenue) OVER
      (PARTITION BY Product_ID ORDER BY SalesMonth) AS ChangeFromPreviousMonth
FROM MonthlySales
ORDER BY Product_ID, SalesMonth;
