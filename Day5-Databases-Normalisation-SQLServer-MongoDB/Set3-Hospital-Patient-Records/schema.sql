-- Day 5 - Set 3: Hospital Patient Records and Clinical Notes
-- Run in SQL Server Management Studio.

IF DB_ID(N'HospitalRecordsDB') IS NULL
    CREATE DATABASE HospitalRecordsDB;
GO
USE HospitalRecordsDB;
GO

CREATE TABLE dbo.Department (
    DepartmentID INT NOT NULL CONSTRAINT PK_Department PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL CONSTRAINT UQ_Department_Name UNIQUE
);
GO

CREATE TABLE dbo.Patient (
    PatientID INT NOT NULL CONSTRAINT PK_Patient PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    AddressLine VARCHAR(200) NOT NULL,
    DateOfBirth DATE NULL
);
GO

CREATE TABLE dbo.Doctor (
    DoctorID INT NOT NULL CONSTRAINT PK_Doctor PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    CONSTRAINT FK_Doctor_Department FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Department(DepartmentID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE dbo.Visit (
    VisitID INT NOT NULL CONSTRAINT PK_Visit PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Prescription VARCHAR(500) NULL,
    Status VARCHAR(20) NOT NULL CONSTRAINT DF_Visit_Status DEFAULT ('Open'),
    CONSTRAINT CK_Visit_VisitDate CHECK (VisitDate <= CONVERT(date, GETDATE())),
    CONSTRAINT CK_Visit_Status CHECK (Status IN ('Open','In Progress','Closed')),
    CONSTRAINT FK_Visit_Patient FOREIGN KEY (PatientID)
        REFERENCES dbo.Patient(PatientID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Visit_Doctor FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctor(DoctorID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE dbo.Billing (
    BillingID INT NOT NULL CONSTRAINT PK_Billing PRIMARY KEY,
    VisitID INT NOT NULL,
    BillAmount DECIMAL(12,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL CONSTRAINT DF_Billing_PaymentStatus DEFAULT ('Pending'),
    CONSTRAINT UQ_Billing_Visit UNIQUE (VisitID),
    CONSTRAINT CK_Billing_BillAmount CHECK (BillAmount >= 0),
    CONSTRAINT FK_Billing_Visit FOREIGN KEY (VisitID)
        REFERENCES dbo.Visit(VisitID)
        ON DELETE CASCADE ON UPDATE NO ACTION
);
GO

-- Verify the five original tables.
SELECT name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo')
ORDER BY name;
GO
