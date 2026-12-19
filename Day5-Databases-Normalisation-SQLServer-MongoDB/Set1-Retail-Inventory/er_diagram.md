# Set 1 – 3NF Normalisation and ER Diagram

## Entities and attributes

- **Supplier**: SupplierID (PK), SupplierName (UNIQUE), SupplierPhone
- **Category**: CategoryID (PK), CategoryName (UNIQUE)
- **Warehouse**: WarehouseID (PK), WarehouseName (UNIQUE), Location
- **Product**: ProductID (PK), SKU (UNIQUE), ProductName, CategoryID (FK), SupplierID (FK), ReorderLevel, IsDiscontinued
- **Inventory**: ProductID (PK, FK), WarehouseID (PK, FK), Quantity, LastUpdated

## Relationships

- Supplier (1) to Product (many)
- Category (1) to Product (many)
- Product (1) to Inventory (many)
- Warehouse (1) to Inventory (many)

Inventory uses a composite primary key: (ProductID, WarehouseID).

## Mermaid ER diagram

```mermaid
erDiagram
    SUPPLIER ||--o{ PRODUCT : supplies
    CATEGORY ||--o{ PRODUCT : classifies
    PRODUCT ||--o{ INVENTORY : has
    WAREHOUSE ||--o{ INVENTORY : stores

    SUPPLIER {
        int SupplierID PK
        string SupplierName UK
        string SupplierPhone
    }
    CATEGORY {
        int CategoryID PK
        string CategoryName UK
    }
    WAREHOUSE {
        int WarehouseID PK
        string WarehouseName UK
        string Location
    }
    PRODUCT {
        int ProductID PK
        string SKU UK
        string ProductName
        int CategoryID FK
        int SupplierID FK
        int ReorderLevel
        boolean IsDiscontinued
    }
    INVENTORY {
        int ProductID PK, FK
        int WarehouseID PK, FK
        int Quantity
        datetime LastUpdated
    }
```

## Normalisation summary

1. **1NF:** Store one atomic value in each cell; avoid repeating groups.
2. **2NF:** Non-key attributes depend on the whole key. Inventory.Quantity depends on both ProductID and WarehouseID.
3. **3NF:** Supplier phone, category name and warehouse details are stored with their own entities instead of being repeated in product/stock rows. Product attributes depend on ProductID; inventory quantity depends on its composite key.
