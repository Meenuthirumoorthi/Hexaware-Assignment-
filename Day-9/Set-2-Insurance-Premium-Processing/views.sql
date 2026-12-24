/*
Assumed tables:
Policies(PolicyID, CustomerID, AgentID, DueDate, Status, Premium, SensitiveMedicalData)
Customers(CustomerID, CustomerName, Email, Phone)
*/
CREATE OR ALTER VIEW dbo.vw_policy_due
AS
SELECT p.PolicyID, p.CustomerID, c.CustomerName, c.Email, c.Phone,
       p.AgentID, p.DueDate, p.Status, p.Premium
FROM dbo.Policies AS p
JOIN dbo.Customers AS c ON c.CustomerID = p.CustomerID
WHERE p.DueDate >= CONVERT(date, SYSDATETIME())
  AND p.DueDate < DATEADD(DAY, 31, CONVERT(date, SYSDATETIME()));
GO

-- SensitiveMedicalData is intentionally excluded from the view.
