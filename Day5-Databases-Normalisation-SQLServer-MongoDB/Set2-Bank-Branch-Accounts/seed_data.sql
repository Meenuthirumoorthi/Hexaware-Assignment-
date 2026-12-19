-- Day 5 - Set 2: Bank Branch Accounts and Customer Activity
-- Run schema.sql first, then run this file in SSMS.

USE BankBranchDB;
GO

INSERT INTO dbo.Customer (CustomerName, AddressLine) VALUES
('Arun Kumar','12 Lake Road, Coimbatore'),
('Priya Sharma','24 Park Street, Chennai'),
('Karthik Raj','8 Market Road, Salem'),
('Divya Nair','19 Temple Street, Madurai'),
('Rahul Das','7 Hill View, Erode'),
('Meera Iyer','31 River Road, Trichy'),
('Vijay Anand','5 School Street, Coimbatore'),
('Anitha Rao','42 Garden Road, Bengaluru'),
('Suresh Babu','16 Main Road, Hyderabad'),
('Nila Devi','9 Cross Street, Mumbai');
GO

INSERT INTO dbo.Branch (BranchName, City) VALUES
('Central Branch','Coimbatore'),
('Main Branch','Chennai'),
('Salem Branch','Salem'),
('Madurai Branch','Madurai'),
('Erode Branch','Erode');
GO

INSERT INTO dbo.RelationshipManager (BranchID, ManagerName) VALUES
(1,'R. Kumar'),(2,'S. Priya'),(3,'M. Karthik'),(4,'A. Divya'),(5,'V. Rahul');
GO

INSERT INTO dbo.AccountType (AccountTypeName) VALUES
('Savings'),('Current'),('Fixed Deposit');
GO

INSERT INTO dbo.Account
(AccountNumber, CustomerID, BranchID, AccountTypeID, ManagerID, Balance, OpenedDate) VALUES
('ACC10001',1,1,1,1,25000.00,'2026-10-02'),
('ACC10002',2,2,1,2,45000.00,'2026-10-05'),
('ACC10003',3,3,2,3,75000.00,'2026-10-09'),
('ACC10004',4,4,1,4,32000.00,'2026-10-12'),
('ACC10005',5,5,3,5,100000.00,'2026-10-15'),
('ACC10006',6,1,1,1,18000.00,'2026-11-01'),
('ACC10007',7,1,2,1,62000.00,'2026-11-05'),
('ACC10008',8,2,1,2,55000.00,'2026-11-12'),
('ACC10009',9,3,1,3,28000.00,'2026-12-01'),
('ACC10010',10,4,3,4,90000.00,'2026-12-04');
GO

-- Add each account's primary holder to the bridge table.
INSERT INTO dbo.AccountHolder (AccountID, CustomerID, HolderRole)
SELECT AccountID, CustomerID, 'Primary'
FROM dbo.Account;
GO

-- Verify sample data counts
SELECT 'Customer' AS TableName, COUNT(*) AS TotalRows FROM dbo.Customer
UNION ALL SELECT 'Branch', COUNT(*) FROM dbo.Branch
UNION ALL SELECT 'RelationshipManager', COUNT(*) FROM dbo.RelationshipManager
UNION ALL SELECT 'AccountType', COUNT(*) FROM dbo.AccountType
UNION ALL SELECT 'Account', COUNT(*) FROM dbo.Account
UNION ALL SELECT 'AccountHolder', COUNT(*) FROM dbo.AccountHolder;
GO

-- Task 3: DROP, TRUNCATE and DELETE comparison on a disposable test table.
CREATE TABLE dbo.OperationTest (
    TestID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30) NOT NULL
);
GO

INSERT INTO dbo.OperationTest (TestValue)
VALUES ('Alpha'),('Beta'),('Gamma');
GO
SELECT 'Initial rows' AS Stage, * FROM dbo.OperationTest;
GO

-- DELETE removes selected rows; identity counter is not reset.
DELETE FROM dbo.OperationTest WHERE TestID = 2;
SELECT 'After DELETE' AS Stage, * FROM dbo.OperationTest;
INSERT INTO dbo.OperationTest (TestValue) VALUES ('AfterDelete');
SELECT 'Identity after DELETE' AS Stage, * FROM dbo.OperationTest;
GO

-- TRUNCATE removes all rows and resets identity.
TRUNCATE TABLE dbo.OperationTest;
INSERT INTO dbo.OperationTest (TestValue) VALUES ('AfterTruncate');
SELECT 'Identity after TRUNCATE' AS Stage, * FROM dbo.OperationTest;
GO

-- TRUNCATE can be rolled back inside an explicit transaction in SQL Server.
BEGIN TRANSACTION;
TRUNCATE TABLE dbo.OperationTest;
SELECT 'Inside transaction after TRUNCATE (zero rows expected)' AS Stage, * FROM dbo.OperationTest;
ROLLBACK TRANSACTION;
SELECT 'After ROLLBACK (row restored)' AS Stage, * FROM dbo.OperationTest;
GO

-- DROP removes the table definition and its data.
DROP TABLE dbo.OperationTest;
GO
-- The table no longer exists; this metadata query should return no rows.
SELECT name FROM sys.tables WHERE name = 'OperationTest';
GO

-- Task 4: Insert, update and delete sample records.
INSERT INTO dbo.Customer (CustomerName, AddressLine)
VALUES ('Test Customer','100 Test Street');
GO

UPDATE dbo.Account
SET Balance = Balance + 1000
WHERE AccountNumber = 'ACC10001';
GO

SELECT AccountNumber, Balance
FROM dbo.Account
WHERE AccountNumber = 'ACC10001';
GO

DELETE FROM dbo.Customer
WHERE CustomerName = 'Test Customer';
GO

-- Accounts opened during the last quarter of 2026 with balance above 30000.
-- Example period: 2026-10-01 through 2026-12-31.
SELECT a.AccountNumber, c.CustomerName, a.OpenedDate, a.Balance,
       b.BranchName, at.AccountTypeName
FROM dbo.Account AS a
JOIN dbo.Customer AS c ON a.CustomerID = c.CustomerID
JOIN dbo.Branch AS b ON a.BranchID = b.BranchID
JOIN dbo.AccountType AS at ON a.AccountTypeID = at.AccountTypeID
WHERE a.OpenedDate BETWEEN '2026-10-01' AND '2026-12-31'
  AND a.Balance > 30000
  AND b.City IN ('Chennai','Coimbatore','Salem','Madurai','Erode')
  AND (at.AccountTypeName = 'Savings' OR at.AccountTypeName = 'Current')
ORDER BY a.OpenedDate;
GO
