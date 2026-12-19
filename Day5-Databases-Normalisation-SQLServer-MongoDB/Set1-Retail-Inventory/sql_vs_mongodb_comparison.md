# SQL Server vs MongoDB – Set 1 Comparison

| Purpose | SQL Server | MongoDB |
|---|---|---|
| Create database | `CREATE DATABASE` | `use RetailReviewDB` / `getSiblingDB()` |
| Create structure | `CREATE TABLE` | `createCollection()` |
| Insert records | `INSERT INTO` | `insertMany()` |
| Retrieve records | `SELECT` | `find()` |
| Update records | `UPDATE ... WHERE` | `updateOne()` |
| Delete records | `DELETE ... WHERE` | `deleteOne()` |
| Validation | `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `NOT NULL` | `$jsonSchema` validator |
| Data model | Relational tables with rows and columns | BSON documents with flexible fields |

## Conclusion

SQL Server is suitable for structured retail information such as products, suppliers, categories, warehouses and inventory because it supports relational tables, keys and integrity constraints. MongoDB is suitable for flexible information such as customer reviews and search activity because documents can contain optional or varying fields.
