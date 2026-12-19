# Set 3 – Hospital Patient Records and Clinical Notes

## Normalised tables and purpose

- **Patient**: PatientID (PK), PatientName, AddressLine, DateOfBirth, insurance_id (added later using ALTER TABLE). Stores patient demographics once.
- **Doctor**: DoctorID (PK), DoctorName, DepartmentID (FK). Stores doctor details once.
- **Department**: DepartmentID (PK), DepartmentName (UNIQUE). Stores department details once.
- **Visit**: VisitID (PK), PatientID (FK), DoctorID (FK), VisitDate, Diagnosis, Prescription, Status. Stores each patient consultation.
- **Billing**: BillingID (PK), VisitID (FK, UNIQUE), BillAmount, PaymentStatus. Stores billing details separately from clinical visit details.

## Decomposition to 3NF

1. **1NF:** Split the wide spreadsheet into atomic fields; each visit is represented as one row and repeating patient, doctor and billing details are not stored as lists in a cell.
2. **2NF:** Each table uses a single-column primary key, so every non-key attribute depends on the whole key. Visit-specific facts are stored under VisitID; billing facts are stored under BillingID.
3. **3NF:** Patient address and date of birth depend on PatientID; doctor name and department assignment depend on DoctorID; department name depends on DepartmentID; visit diagnosis and prescription depend on VisitID; bill amount depends on BillingID. Department and doctor details are not repeated in every visit row.

## ER diagram

```mermaid
erDiagram
    PATIENT ||--o{ VISIT : attends
    DOCTOR ||--o{ VISIT : conducts
    DEPARTMENT ||--o{ DOCTOR : contains
    VISIT ||--o| BILLING : generates

    PATIENT {
        int PatientID PK
        string PatientName
        string AddressLine
        date DateOfBirth
        string insurance_id
    }
    DEPARTMENT {
        int DepartmentID PK
        string DepartmentName UK
    }
    DOCTOR {
        int DoctorID PK
        string DoctorName
        int DepartmentID FK
    }
    VISIT {
        int VisitID PK
        int PatientID FK
        int DoctorID FK
        date VisitDate
        string Diagnosis
        string Prescription
        string Status
    }
    BILLING {
        int BillingID PK
        int VisitID FK, UK
        decimal BillAmount
        string PaymentStatus
    }
```

## Three assumptions

1. Each visit is associated with exactly one patient and one doctor; a patient and a doctor can each have many visits.
2. Each visit can generate at most one billing record for this assignment, so Billing.VisitID is UNIQUE. A visit may temporarily have no billing record.
3. A doctor belongs to one department at a time. Department changes are represented by updating the doctor's DepartmentID; historical department assignment is outside this simplified model.

## ALTER TABLE operations and their effects

- **Add insurance_id:** `ALTER TABLE dbo.Patient ADD insurance_id VARCHAR(30) NULL;` adds an optional insurance identifier to existing patient records. Existing rows initially contain NULL.
- **Rename table:** `sys.sp_rename 'dbo.Visit', 'PatientVisit';` changes the table name. Its existing rows and constraints remain; later queries must use the new name.
- **Drop constraint:** `ALTER TABLE dbo.PatientVisit DROP CONSTRAINT CK_Visit_VisitDate;` removes the visit-date CHECK rule. After this operation, SQL Server no longer enforces that particular date restriction. This is done only to demonstrate the requested DDL operation.
