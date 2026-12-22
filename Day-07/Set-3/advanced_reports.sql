/*
Day 7 - Set 3: Retail Returns and Refunds
SQL Server 2025
Assumed tables:
Products(ProductID, ProductName)
Customers(CustomerID, CustomerName)
Stores(StoreID, StoreName, Region)
Employees(EmployeeID, EmployeeName, ManagerID, StoreID)
Sales(SaleID, ProductID, CustomerID, StoreID, SaleDate, Quantity, SaleAmount)
Returns(ReturnID, SaleID, ProductID, CustomerID, StoreID, ReturnDate, Quantity, ReturnReason)
Refunds(RefundID, ReturnID, RefundDate, RefundAmount)
*/
-- 1. Products with return rate above 10 percent (return units / sold units).
SELECT p.ProductID, p.ProductName,
       CAST(SUM(COALESCE(r.Quantity, 0)) AS DECIMAL(12,2)) /
       NULLIF(SUM(s.Quantity), 0) AS ReturnRate
FROM Products p
JOIN Sales s ON s.ProductID = p.ProductID
LEFT JOIN Returns r ON r.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
HAVING CAST(SUM(COALESCE(r.Quantity, 0)) AS DECIMAL(12,2)) /
       NULLIF(SUM(s.Quantity), 0) > 0.10;

-- 2. Customers with returns but no refund (NOT EXISTS).
SELECT DISTINCT c.CustomerID, c.CustomerName
FROM Customers c JOIN Returns r ON r.CustomerID = c.CustomerID
WHERE NOT EXISTS (SELECT 1 FROM Refunds f WHERE f.ReturnID = r.ReturnID);

-- 3. Stores with highest total refund value.
SELECT st.StoreID, st.StoreName, SUM(f.RefundAmount) AS TotalRefund
FROM Stores st
JOIN Returns r ON r.StoreID = st.StoreID
JOIN Refunds f ON f.ReturnID = r.ReturnID
GROUP BY st.StoreID, st.StoreName
ORDER BY TotalRefund DESC;

-- 4. Employees and their managers (self join).
SELECT e.EmployeeName AS Employee, m.EmployeeName AS Manager
FROM Employees e LEFT JOIN Employees m ON m.EmployeeID = e.ManagerID;

-- 5. All stores and refund totals, including stores with no refunds (LEFT JOIN).
SELECT st.StoreName, COALESCE(SUM(f.RefundAmount), 0) AS RefundTotal
FROM Stores st
LEFT JOIN Returns r ON r.StoreID = st.StoreID
LEFT JOIN Refunds f ON f.ReturnID = r.ReturnID
GROUP BY st.StoreName;

-- 6. Demonstrate NOT IN NULL pitfall: if subquery returns NULL, no rows qualify.
-- Review the result of this query; it can return zero rows if Returns.CustomerID has NULL.
SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE c.CustomerID NOT IN (SELECT r.CustomerID FROM Returns r);

-- 7. Correct NULL-safe version using NOT EXISTS.
SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM Returns r WHERE r.CustomerID = c.CustomerID
);

-- 8. Stores whose refund total is greater than ANY other store total in their region.
WITH StoreRefunds AS (
  SELECT st.StoreID, st.StoreName, st.Region,
         COALESCE(SUM(f.RefundAmount), 0) AS RefundTotal
  FROM Stores st
  LEFT JOIN Returns r ON r.StoreID = st.StoreID
  LEFT JOIN Refunds f ON f.ReturnID = r.ReturnID
  GROUP BY st.StoreID, st.StoreName, st.Region
)
SELECT a.*
FROM StoreRefunds a
WHERE a.RefundTotal > ANY (
  SELECT b.RefundTotal FROM StoreRefunds b
  WHERE b.Region = a.Region AND b.StoreID <> a.StoreID
);

-- 9. Stores whose refund total is greater than ALL other store totals in their region.
WITH StoreRefunds AS (
  SELECT st.StoreID, st.StoreName, st.Region,
         COALESCE(SUM(f.RefundAmount), 0) AS RefundTotal
  FROM Stores st
  LEFT JOIN Returns r ON r.StoreID = st.StoreID
  LEFT JOIN Refunds f ON f.ReturnID = r.ReturnID
  GROUP BY st.StoreID, st.StoreName, st.Region
)
SELECT a.*
FROM StoreRefunds a
WHERE a.RefundTotal > ALL (
  SELECT b.RefundTotal FROM StoreRefunds b
  WHERE b.Region = a.Region AND b.StoreID <> a.StoreID
);

-- 10. Two-level nested subquery: products whose return count exceeds average product return count.
SELECT p.ProductID, p.ProductName
FROM Products p
WHERE (SELECT COUNT(*) FROM Returns r WHERE r.ProductID = p.ProductID) >
      (SELECT AVG(ProductReturnCount)
       FROM (SELECT COUNT(*) AS ProductReturnCount
             FROM Returns GROUP BY ProductID) counts);

-- Additional nested query: customers whose refund total exceeds average customer refund total.
SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE (SELECT COALESCE(SUM(f.RefundAmount), 0)
       FROM Returns r JOIN Refunds f ON f.ReturnID = r.ReturnID
       WHERE r.CustomerID = c.CustomerID) >
      (SELECT AVG(CustomerRefundTotal)
       FROM (SELECT SUM(f2.RefundAmount) AS CustomerRefundTotal
             FROM Returns r2 JOIN Refunds f2 ON f2.ReturnID = r2.ReturnID
             GROUP BY r2.CustomerID) totals);
