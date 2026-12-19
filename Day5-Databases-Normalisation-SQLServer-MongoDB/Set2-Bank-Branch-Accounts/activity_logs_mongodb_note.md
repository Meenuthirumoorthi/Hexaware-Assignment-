# Why Customer Activity Logs Fit MongoDB

Customer activity logs are suitable for MongoDB because each event is a self-contained document and may contain different optional details, such as device, city, browser, IP metadata, event type and timestamp. A capped collection is useful for a bounded, high-volume log because it maintains a fixed storage size and naturally retains recent records as older records are overwritten when the cap is reached.

For this assignment, the `activityLogs` collection is created as a capped collection with a 1 MB size limit and a maximum of 1,000 documents. The script inserts 20 login-event documents and retrieves the latest five login events for one customer using a descending timestamp sort and `limit(5)`.

SQL Server remains appropriate for core banking records such as customers, accounts, branches and balances because these records need relational integrity, constraints and transactions. MongoDB is used here for flexible activity-event records, not as a replacement for the bank's authoritative account ledger.
