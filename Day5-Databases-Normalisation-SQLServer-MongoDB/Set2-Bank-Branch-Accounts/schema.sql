-- Day 5 - Set 2: Bank Branch Accounts and Customer Activity
-- Run in SQL Server Management Studio.

IF DB_ID(N'BankBranchDB') IS NULL
    CREATE DATABASE BankBranchDB;
GO
USE BankBranchDB;
GO

CREATE TABLE dbo.Customer (
    CustomerID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customer PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    AddressLine VARCHAR(200) NOT NULL
);
GO

CREATE TABLE dbo.Branch (
    BranchID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Branch PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(80) NOT NULL,
    CONSTRAINT UQ_Branch_Name_City UNIQUE (BranchName, City)
);
GO

CREATE TABLE dbo.RelationshipManager (
    ManagerID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_RelationshipManager PRIMARY KEY,
    BranchID INT NOT NULL,
    ManagerName VARCHAR(100) NOT NULL,
    CONSTRAINT FK_Manager_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branch(BranchID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE dbo.AccountType (
    AccountTypeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AccountType PRIMARY KEY,
    AccountTypeName VARCHAR(40) NOT NULL CONSTRAINT UQ_AccountType_Name UNIQUE
);
GO

CREATE TABLE dbo.Account (
    AccountID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Account PRIMARY KEY,
    AccountNumber VARCHAR(20) NOT NULL CONSTRAINT UQ_Account_Number UNIQUE,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    ManagerID INT NOT NULL,
    Balance DECIMAL(14,2) NOT NULL,
    OpenedDate DATE NOT NULL CONSTRAINT DF_Account_OpenedDate DEFAULT (CONVERT(date, GETDATE())),
    CONSTRAINT CK_Account_Balance_NonNegative CHECK (Balance >= 0),
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customer(CustomerID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Account_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branch(BranchID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Account_Type FOREIGN KEY (AccountTypeID)
        REFERENCES dbo.AccountType(AccountTypeID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Account_Manager FOREIGN KEY (ManagerID)
        REFERENCES dbo.RelationshipManager(ManagerID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- Supports joint accounts. The pair is a composite primary key.
CREATE TABLE dbo.AccountHolder (
    AccountID INT NOT NULL,
    CustomerID INT NOT NULL,
    HolderRole VARCHAR(30) NOT NULL CONSTRAINT DF_AccountHolder_Role DEFAULT ('Primary'),
    CONSTRAINT PK_AccountHolder PRIMARY KEY (AccountID, CustomerID),
    CONSTRAINT FK_AccountHolder_Account FOREIGN KEY (AccountID)
        REFERENCES dbo.Account(AccountID)
        ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_AccountHolder_Customer FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customer(CustomerID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- Verify created tables
SELECT name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')
ORDER BY name;
GO
