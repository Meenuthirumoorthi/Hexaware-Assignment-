-- Day 5 - Set 1: Retail Inventory and Product Reviews
-- SQL Server seed data, negative tests, UPDATE and DELETE demonstrations.
-- Run schema.sql successfully before running this file.

USE RetailInventoryDB;
GO

-- Seed data: 10 rows per table
INSERT INTO dbo.Supplier (SupplierID, SupplierName, SupplierPhone) VALUES
(1,'ABC Traders','9876543210'),
(2,'XYZ Suppliers','9876543211'),
(3,'Global Tech','9876543212'),
(4,'Smart Distributors','9876543213'),
(5,'Prime Wholesale','9876543214'),
(6,'City Supplies','9876543215'),
(7,'NextGen Products','9876543216'),
(8,'Reliable Stores','9876543217'),
(9,'Metro Traders','9876543218'),
(10,'Universal Supply','9876543219');
GO

INSERT INTO dbo.Category (CategoryID, CategoryName) VALUES
(1,'Electronics'),(2,'Accessories'),(3,'Furniture'),(4,'Stationery'),
(5,'Appliances'),(6,'Clothing'),(7,'Footwear'),(8,'Sports'),
(9,'Books'),(10,'Home Decor');
GO

INSERT INTO dbo.Warehouse (WarehouseID, WarehouseName, Location) VALUES
(1,'Central Warehouse','Chennai'),
(2,'North Warehouse','Coimbatore'),
(3,'South Warehouse','Madurai'),
(4,'East Warehouse','Salem'),
(5,'West Warehouse','Trichy'),
(6,'City Warehouse','Erode'),
(7,'Main Storage','Bengaluru'),
(8,'Regional Storage','Hyderabad'),
(9,'Metro Storage','Mumbai'),
(10,'Backup Warehouse','Pune');
GO

INSERT INTO dbo.Product
(ProductID, SKU, ProductName, CategoryID, SupplierID, ReorderLevel, IsDiscontinued) VALUES
(1,'P101','Laptop',1,1,5,0),
(2,'P102','Wireless Mouse',2,2,10,0),
(3,'P103','Keyboard',2,1,5,0),
(4,'P104','Office Chair',3,3,4,0),
(5,'P105','Notebook',4,4,20,0),
(6,'P106','Refrigerator',5,5,3,0),
(7,'P107','Sports Shoes',7,6,8,0),
(8,'P108','Programming Book',9,7,5,0),
(9,'P109','Old Monitor',1,8,2,1),
(10,'P110','Old Printer',1,9,3,1);
GO

INSERT INTO dbo.Inventory (ProductID, WarehouseID, Quantity) VALUES
(1,1,15),(2,2,30),(3,1,20),(4,3,12),(5,4,100),
(6,5,8),(7,6,25),(8,7,40),(9,8,5),(10,9,3);
GO

-- Verify at least 10 rows in each table
SELECT 'Supplier' AS TableName, COUNT(*) AS TotalRows FROM dbo.Supplier
UNION ALL SELECT 'Category', COUNT(*) FROM dbo.Category
UNION ALL SELECT 'Warehouse', COUNT(*) FROM dbo.Warehouse
UNION ALL SELECT 'Product', COUNT(*) FROM dbo.Product
UNION ALL SELECT 'Inventory', COUNT(*) FROM dbo.Inventory;
GO

-- Four deliberate failures. Each TRY/CATCH prints the expected error.
-- Test 1: duplicate SKU (UNIQUE constraint)
BEGIN TRY
    INSERT INTO dbo.Product (ProductID, SKU, ProductName, CategoryID, SupplierID)
    VALUES (11, 'P101', 'Duplicate Laptop', 1, 1);
END TRY
BEGIN CATCH
    PRINT 'TEST 1 - Expected failure: duplicate SKU.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 2: missing parent supplier (FOREIGN KEY constraint)
BEGIN TRY
    INSERT INTO dbo.Product (ProductID, SKU, ProductName, CategoryID, SupplierID)
    VALUES (12, 'P111', 'Test Product', 1, 999);
END TRY
BEGIN CATCH
    PRINT 'TEST 2 - Expected failure: missing supplier.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 3: negative inventory quantity (CHECK constraint)
BEGIN TRY
    INSERT INTO dbo.Inventory (ProductID, WarehouseID, Quantity)
    VALUES (1, 10, -5);
END TRY
BEGIN CATCH
    PRINT 'TEST 3 - Expected failure: negative quantity.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 4: NULL mandatory product name (NOT NULL constraint)
BEGIN TRY
    INSERT INTO dbo.Product (ProductID, SKU, ProductName, CategoryID, SupplierID)
    VALUES (13, 'P112', NULL, 1, 1);
END TRY
BEGIN CATCH
    PRINT 'TEST 4 - Expected failure: NULL product name.';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Task 4: display supplier phone before UPDATE
SELECT SupplierID, SupplierName, SupplierPhone
FROM dbo.Supplier
WHERE SupplierID = 1;
GO

-- Correct supplier phone
UPDATE dbo.Supplier
SET SupplierPhone = '9000012345'
WHERE SupplierID = 1;
GO

-- Display supplier phone after UPDATE
SELECT SupplierID, SupplierName, SupplierPhone
FROM dbo.Supplier
WHERE SupplierID = 1;
GO

-- Display discontinued products before DELETE
SELECT ProductID, SKU, ProductName, IsDiscontinued
FROM dbo.Product
WHERE IsDiscontinued = 1;
GO

-- Delete discontinued products; related Inventory rows cascade automatically
DELETE FROM dbo.Product
WHERE IsDiscontinued = 1;
GO

-- Verify no discontinued products remain and related inventory rows are gone
SELECT ProductID, SKU, ProductName, IsDiscontinued
FROM dbo.Product
WHERE IsDiscontinued = 1;
GO

SELECT *
FROM dbo.Inventory
ORDER BY ProductID, WarehouseID;
GO
