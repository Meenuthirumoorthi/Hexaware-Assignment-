-- Day 5 - Set 3: Hospital Patient Records and Clinical Notes
-- Run schema.sql first, then run this file in SSMS.

USE HospitalRecordsDB;
GO

INSERT INTO dbo.Department (DepartmentID, DepartmentName) VALUES
(1,'Cardiology'),(2,'Neurology'),(3,'Orthopedics'),
(4,'Pediatrics'),(5,'Dermatology');
GO

INSERT INTO dbo.Patient (PatientID, PatientName, AddressLine, DateOfBirth) VALUES
(1,'Arun Kumar','12 Lake Road, Coimbatore','1985-04-12'),
(2,'Priya Sharma','24 Park Street, Chennai','1990-08-21'),
(3,'Karthik Raj','8 Market Road, Salem','1978-02-15'),
(4,'Divya Nair','19 Temple Street, Madurai','2001-11-03'),
(5,'Rahul Das','7 Hill View, Erode','1969-06-28'),
(6,'Meera Iyer','31 River Road, Trichy','1995-01-17'),
(7,'Vijay Anand','5 School Street, Coimbatore','1982-09-09'),
(8,'Anitha Rao','42 Garden Road, Bengaluru','2010-03-30'),
(9,'Suresh Babu','16 Main Road, Hyderabad','1972-12-05'),
(10,'Nila Devi','9 Cross Street, Mumbai','1988-07-14');
GO

INSERT INTO dbo.Doctor (DoctorID, DoctorName, DepartmentID) VALUES
(1,'Dr. Ramesh',1),(2,'Dr. Kavitha',2),(3,'Dr. Senthil',3),
(4,'Dr. Lakshmi',4),(5,'Dr. Farah',5);
GO

INSERT INTO dbo.Visit
(VisitID, PatientID, DoctorID, VisitDate, Diagnosis, Prescription) VALUES
(101,1,1,'2026-11-03','Hypertension','Lifestyle changes and prescribed medication'),
(102,2,2,'2026-11-07','Migraine','Prescribed migraine management'),
(103,3,3,'2026-11-12','Knee pain','Physiotherapy advised'),
(104,4,4,'2026-11-15','Seasonal fever','Fluids and rest'),
(105,5,1,'2026-11-20','Chest discomfort','Cardiac evaluation advised'),
(106,6,5,'2026-12-02','Skin allergy','Topical treatment prescribed'),
(107,7,3,'2026-12-05','Back pain','Posture correction and exercise'),
(108,8,4,'2026-12-08','Common cold','Supportive care'),
(109,9,2,'2026-12-10','Headache','Follow-up advised'),
(110,10,1,'2026-12-12','High blood pressure','Blood pressure monitoring');
GO

INSERT INTO dbo.Billing (BillingID, VisitID, BillAmount, PaymentStatus) VALUES
(201,101,850.00,'Paid'),(202,102,1200.00,'Pending'),
(203,103,950.00,'Paid'),(204,104,500.00,'Paid'),
(205,105,1800.00,'Pending'),(206,106,700.00,'Paid'),
(207,107,650.00,'Pending'),(208,108,400.00,'Paid'),
(209,109,600.00,'Paid'),(210,110,1000.00,'Pending');
GO

-- Verify sample row counts.
SELECT 'Department' AS TableName, COUNT(*) AS TotalRows FROM dbo.Department
UNION ALL SELECT 'Patient', COUNT(*) FROM dbo.Patient
UNION ALL SELECT 'Doctor', COUNT(*) FROM dbo.Doctor
UNION ALL SELECT 'Visit', COUNT(*) FROM dbo.Visit
UNION ALL SELECT 'Billing', COUNT(*) FROM dbo.Billing;
GO

-- Task 2: Show that Status defaults to 'Open' when omitted.
INSERT INTO dbo.Visit
(VisitID, PatientID, DoctorID, VisitDate, Diagnosis, Prescription)
VALUES (111,1,1,'2026-12-14','Routine follow-up','Review after two weeks');
GO
SELECT VisitID, Status
FROM dbo.Visit
WHERE VisitID = 111;
GO

-- Task 3: ALTER TABLE - add insurance_id.
ALTER TABLE dbo.Patient
ADD insurance_id VARCHAR(30) NULL;
GO

-- Record an example insurance identifier.
UPDATE dbo.Patient
SET insurance_id = 'INS-1001'
WHERE PatientID = 1;
GO

SELECT PatientID, PatientName, insurance_id
FROM dbo.Patient
WHERE PatientID = 1;
GO

-- Rename Visit table to PatientVisit.
EXEC sys.sp_rename 'dbo.Visit', 'PatientVisit';
GO

-- Drop the visit-date CHECK constraint and document the change.
ALTER TABLE dbo.PatientVisit
DROP CONSTRAINT CK_Visit_VisitDate;
GO

-- Verify renamed table and remaining constraints.
SELECT name AS TableName
FROM sys.tables
WHERE name = 'PatientVisit';
GO

SELECT name AS RemainingConstraint
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('dbo.PatientVisit');
GO

-- Task 4: Insert, update and delete sample data.
INSERT INTO dbo.Patient (PatientID, PatientName, AddressLine, DateOfBirth)
VALUES (11,'Temporary Patient','1 Sample Street','1999-01-01');
GO

UPDATE dbo.Patient
SET AddressLine = 'Updated Address, Coimbatore'
WHERE PatientID = 11;
GO

SELECT PatientID, PatientName, AddressLine
FROM dbo.Patient
WHERE PatientID = 11;
GO

DELETE FROM dbo.Patient
WHERE PatientID = 11;
GO

-- Patients visited during December 2026.
SELECT p.PatientID, p.PatientName, v.VisitDate, v.Diagnosis
FROM dbo.Patient AS p
JOIN dbo.PatientVisit AS v ON p.PatientID = v.PatientID
WHERE v.VisitDate >= '2026-12-01'
  AND v.VisitDate < '2027-01-01'
ORDER BY v.VisitDate;
GO

-- Doctors in departments whose names contain 'Cardio'.
SELECT d.DoctorID, d.DoctorName, dep.DepartmentName
FROM dbo.Doctor AS d
JOIN dbo.Department AS dep ON d.DepartmentID = dep.DepartmentID
WHERE dep.DepartmentName LIKE '%Cardio%';
GO

-- Demonstrate non-negative billing amount constraint.
-- Uncomment to test expected failure:
-- INSERT INTO dbo.Billing (BillingID, VisitID, BillAmount)
-- VALUES (999, 101, -100);
