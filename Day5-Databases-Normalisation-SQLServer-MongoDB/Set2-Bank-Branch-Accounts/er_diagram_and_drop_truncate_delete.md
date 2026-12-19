# Set 2 – Normalisation, Keys and DROP/TRUNCATE/DELETE Notes

## Normalised entities

- **Customer**: CustomerID (PK), CustomerName, AddressLine
- **Branch**: BranchID (PK), BranchName, City
- **RelationshipManager**: ManagerID (PK), BranchID (FK), ManagerName
- **AccountType**: AccountTypeID (PK), AccountTypeName (UNIQUE)
- **Account**: AccountID (PK, IDENTITY), AccountNumber (UNIQUE candidate key), CustomerID (FK), BranchID (FK), AccountTypeID (FK), ManagerID (FK), Balance, OpenedDate
- **AccountHolder**: AccountID (PK, FK), CustomerID (PK, FK), HolderRole

## Candidate and composite keys

- Customer: CustomerID is the candidate key selected as the primary key.
- Branch: BranchID is the primary key; (BranchName, City) is an alternate candidate key because it is constrained UNIQUE.
- RelationshipManager: ManagerID is the candidate key selected as primary key.
- AccountType: AccountTypeID is primary key; AccountTypeName is an alternate candidate key.
- Account: AccountID is the primary key; AccountNumber is an alternate candidate key due to UNIQUE.
- AccountHolder: (AccountID, CustomerID) is a composite candidate key and primary key. It supports joint account holders and prevents duplicate customer/account pairs.

## Normalisation to 3NF / BCNF

1. **1NF:** Each cell stores a single value. Customer address, account number, branch, manager and balance are stored as atomic attributes; repeated customer/account groups are not stored in one cell.
2. **2NF:** In AccountHolder, HolderRole depends on the complete composite key (AccountID, CustomerID). Attributes that depend only on one entity are stored in their own tables.
3. **3NF:** Customer address depends on CustomerID; branch city depends on BranchID; manager name and branch assignment depend on ManagerID; account type name depends on AccountTypeID. These details are separated to remove transitive dependencies from Account.
4. **BCNF:** In each relation, every non-trivial determinant is a candidate key under the stated uniqueness rules.

## ER diagram

```mermaid
erDiagram
    CUSTOMER ||--o{ ACCOUNT : owns
    BRANCH ||--o{ RELATIONSHIP_MANAGER : employs
    BRANCH ||--o{ ACCOUNT : maintains
    RELATIONSHIP_MANAGER ||--o{ ACCOUNT : manages
    ACCOUNT_TYPE ||--o{ ACCOUNT : classifies
    ACCOUNT ||--o{ ACCOUNT_HOLDER : has
    CUSTOMER ||--o{ ACCOUNT_HOLDER : holds

    CUSTOMER {
        int CustomerID PK
        string CustomerName
        string AddressLine
    }
    BRANCH {
        int BranchID PK
        string BranchName
        string City
    }
    RELATIONSHIP_MANAGER {
        int ManagerID PK
        int BranchID FK
        string ManagerName
    }
    ACCOUNT_TYPE {
        int AccountTypeID PK
        string AccountTypeName UK
    }
    ACCOUNT {
        int AccountID PK
        string AccountNumber UK
        int CustomerID FK
        int BranchID FK
        int AccountTypeID FK
        int ManagerID FK
        decimal Balance
        date OpenedDate
    }
    ACCOUNT_HOLDER {
        int AccountID PK, FK
        int CustomerID PK, FK
        string HolderRole
    }
```

## DROP vs TRUNCATE vs DELETE

| Command | What it removes | WHERE allowed? | Identity behaviour | Rollback in SQL Server |
|---|---|---|---|---|
| DELETE | Selected rows or all rows | Yes | Does not reset identity | Can be rolled back in a transaction |
| TRUNCATE TABLE | All rows | No | Resets identity seed | Can be rolled back in a transaction |
| DROP TABLE | Table definition and its data | No | Table and identity are removed | Can be rolled back in a transaction when executed inside a transaction |

The `seed_data.sql` file runs these commands against a disposable `OperationTest` table, checks identity values, demonstrates a TRUNCATE rollback, and drops the test table at the end.
