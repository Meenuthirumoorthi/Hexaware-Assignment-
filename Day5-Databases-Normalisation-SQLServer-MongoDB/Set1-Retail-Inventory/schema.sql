-- Day 5 - Set 1: Retail Inventory and Product Reviews
-- SQL Server schema
-- Run this script in SSMS.

IF DB_ID(N'RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

-- Optional reset: uncomment only if you want to delete and recreate the tables.
-- Drop child tables before parent tables.
-- DROP TABLE IF EXISTS dbo.Inventory;
-- DROP TABLE IF EXISTS dbo.Product;
-- DROP TABLE IF EXISTS dbo.Warehouse;
-- DROP TABLE IF EXISTS dbo.Category;
-- DROP TABLE IF EXISTS dbo.Supplier;
-- GO

CREATE TABLE dbo.Supplier (
    SupplierID INT NOT NULL CONSTRAINT PK_Supplier PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL CONSTRAINT UQ_Supplier_SupplierName UNIQUE,
    SupplierPhone VARCHAR(20) NOT NULL
);
GO

CREATE TABLE dbo.Category (
    CategoryID INT NOT NULL CONSTRAINT PK_Category PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL CONSTRAINT UQ_Category_CategoryName UNIQUE
);
GO

CREATE TABLE dbo.Warehouse (
    WarehouseID INT NOT NULL CONSTRAINT PK_Warehouse PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL CONSTRAINT UQ_Warehouse_WarehouseName UNIQUE,
    Location VARCHAR(100) NOT NULL
);
GO

CREATE TABLE dbo.Product (
    ProductID INT NOT NULL CONSTRAINT PK_Product PRIMARY KEY,
    SKU VARCHAR(20) NOT NULL CONSTRAINT UQ_Product_SKU UNIQUE,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    ReorderLevel INT NOT NULL CONSTRAINT DF_Product_ReorderLevel DEFAULT (5),
    IsDiscontinued BIT NOT NULL CONSTRAINT DF_Product_IsDiscontinued DEFAULT (0),
    CONSTRAINT CK_Product_ReorderLevel CHECK (ReorderLevel >= 0),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryID)
        REFERENCES dbo.Category(CategoryID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierID)
        REFERENCES dbo.Supplier(SupplierID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE dbo.Inventory (
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL CONSTRAINT DF_Inventory_Quantity DEFAULT (0),
    LastUpdated DATETIME2 NOT NULL CONSTRAINT DF_Inventory_LastUpdated DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Inventory PRIMARY KEY (ProductID, WarehouseID),
    CONSTRAINT CK_Inventory_Quantity CHECK (Quantity >= 0),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID)
        REFERENCES dbo.Product(ProductID)
        ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES dbo.Warehouse(WarehouseID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- Verify tables
SELECT name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')
ORDER BY name;
GO
