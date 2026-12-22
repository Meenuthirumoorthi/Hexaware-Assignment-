/*
DAY 7 - SET 3: RETAIL RETURNS AND REFUNDS
SQL SERVER 2025

Assumed tables:
Products(ProductID, ProductName)
Customers(CustomerID, CustomerName)
Stores(StoreID, StoreName, Region)
Employees(EmployeeID, EmployeeName, ManagerID, StoreID)
Sales(SaleID, ProductID, CustomerID, StoreID,
      SaleDate, Quantity, SaleAmount)
Returns(ReturnID, SaleID, ProductID, CustomerID,
        StoreID, ReturnDate, Quantity, ReturnReason)
Refunds(RefundID, ReturnID, RefundDate, RefundAmount)
*/

-- 1. Products with return rate above 10 percent.
-- Aggregate sales and returns separately to prevent duplicate multiplication.
WITH SalesTotals AS (
    SELECT
        ProductID,
        SUM(Quantity) AS TotalSold
    FROM Sales
    GROUP BY ProductID
),
ReturnTotals AS (
    SELECT
        ProductID,
        SUM(Quantity) AS TotalReturned
    FROM Returns
    GROUP BY ProductID
)
SELECT
    p.ProductID,
    p.ProductName,
    COALESCE(rt.TotalReturned, 0) AS TotalReturned,
    st.TotalSold,
    CAST(COALESCE(rt.TotalReturned, 0) AS DECIMAL(12,2))
        / NULLIF(st.TotalSold, 0) * 100 AS ReturnRatePercentage
FROM Products p
INNER JOIN SalesTotals st
    ON p.ProductID = st.ProductID
LEFT JOIN ReturnTotals rt
    ON p.ProductID = rt.ProductID
WHERE CAST(COALESCE(rt.TotalReturned, 0) AS DECIMAL(12,2))
        / NULLIF(st.TotalSold, 0) > 0.10;


-- 2. Customers who have returns but have not received any refund.
SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Returns r
    WHERE r.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Returns r
    INNER JOIN Refunds f
        ON r.ReturnID = f.ReturnID
    WHERE r.CustomerID = c.CustomerID
);


-- 3. Stores ranked by highest total refund value.
SELECT
    s.StoreID,
    s.StoreName,
    SUM(f.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Returns r
    ON s.StoreID = r.StoreID
INNER JOIN Refunds f
    ON r.ReturnID = f.ReturnID
GROUP BY s.StoreID, s.StoreName
ORDER BY TotalRefund DESC;


-- 4. Employees and their managers using SELF JOIN.
SELECT
    e.EmployeeID,
    e.EmployeeName AS Employee,
    m.EmployeeName AS Manager
FROM Employees e
LEFT JOIN Employees m
    ON e.ManagerID = m.EmployeeID;


-- 5. All stores with refund totals, including stores without refunds.
SELECT
    s.StoreID,
    s.StoreName,
    COALESCE(SUM(f.RefundAmount), 0) AS TotalRefund
FROM Stores s
LEFT JOIN Returns r
    ON s.StoreID = r.StoreID
LEFT JOIN Refunds f
    ON r.ReturnID = f.ReturnID
GROUP BY s.StoreID, s.StoreName;


-- 6. Demonstrate the NULL pitfall with NOT IN.
-- If Returns.CustomerID contains NULL, this may return no rows.
SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE c.CustomerID NOT IN (
    SELECT r.CustomerID
    FROM Returns r
);


-- 7. Correct the previous query using NOT EXISTS.
SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Returns r
    WHERE r.CustomerID = c.CustomerID
);


-- 8. Stores whose refund total is greater than ANY other
-- store's refund total in the same region.
WITH StoreRefunds AS (
    SELECT
        s.StoreID,
        s.StoreName,
        s.Region,
        COALESCE(SUM(f.RefundAmount), 0) AS RefundTotal
    FROM Stores s
    LEFT JOIN Returns r
        ON s.StoreID = r.StoreID
    LEFT JOIN Refunds f
        ON r.ReturnID = f.ReturnID
    GROUP BY s.StoreID, s.StoreName, s.Region
)
SELECT *
FROM StoreRefunds sr
WHERE sr.RefundTotal > ANY (
    SELECT other.RefundTotal
    FROM StoreRefunds other
    WHERE other.Region = sr.Region
      AND other.StoreID <> sr.StoreID
);


-- 9. Stores whose refund total is greater than ALL other
-- stores' refund totals in the same region.
WITH StoreRefunds AS (
    SELECT
        s.StoreID,
        s.StoreName,
        s.Region,
        COALESCE(SUM(f.RefundAmount), 0) AS RefundTotal
    FROM Stores s
    LEFT JOIN Returns r
        ON s.StoreID = r.StoreID
    LEFT JOIN Refunds f
        ON r.ReturnID = f.ReturnID
    GROUP BY s.StoreID, s.StoreName, s.Region
)
SELECT *
FROM StoreRefunds sr
WHERE sr.RefundTotal > ALL (
    SELECT other.RefundTotal
    FROM StoreRefunds other
    WHERE other.Region = sr.Region
      AND other.StoreID <> sr.StoreID
);


-- 10. Products whose return count exceeds the average
-- return count per product.
SELECT
    p.ProductID,
    p.ProductName
FROM Products p
WHERE (
    SELECT COUNT(*)
    FROM Returns r
    WHERE r.ProductID = p.ProductID
) > (
    SELECT AVG(CAST(ProductReturnCount AS DECIMAL(18,2)))
    FROM (
        SELECT COUNT(*) AS ProductReturnCount
        FROM Returns
        GROUP BY ProductID
    ) AS ReturnCounts
);


-- ADDITIONAL NESTED SUBQUERY:
-- Customers whose refund total exceeds the average
-- refund total per customer.
WITH CustomerRefunds AS (
    SELECT
        r.CustomerID,
        SUM(f.RefundAmount) AS TotalRefund
    FROM Returns r
    INNER JOIN Refunds f
        ON r.ReturnID = f.ReturnID
    GROUP BY r.CustomerID
)
SELECT
    c.CustomerID,
    c.CustomerName,
    cr.TotalRefund
FROM CustomerRefunds cr
INNER JOIN Customers c
    ON cr.CustomerID = c.CustomerID
WHERE cr.TotalRefund > (
    SELECT AVG(CAST(TotalRefund AS DECIMAL(18,2)))
    FROM CustomerRefunds
);
