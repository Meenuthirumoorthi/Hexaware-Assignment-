# Retail Returns and Refunds

# Join and Subquery Explanation – Retail Returns and Refunds

## Join choices
- INNER JOIN: use when a return must have a matching customer, product, store, or refund.
- LEFT JOIN: use to preserve every store, including stores with no returns or refunds.
- Self JOIN: connect each employee to their manager in the Employees table.
- Multiple $lookup stages: combine returns with product, customer, and feedback documents.

## NULL pitfall: NOT IN
If the subquery used by NOT IN contains a NULL, SQL's three-valued logic can make the predicate UNKNOWN for every candidate row, producing an unexpected empty result. NOT EXISTS is the safer anti-join pattern because it tests for a matching row and is not poisoned by unrelated NULL values.

## ANY and ALL
ANY is true when the comparison succeeds for at least one other store in the same region. ALL is true only when it succeeds for every other store in that region. NULL refund amounts are converted to zero in the store totals.

## Nested subqueries
The SQL file includes nested comparisons for product return counts and customer refund totals. Run the queries against the same dataset to inspect the returned rows. Actual result values depend on the database contents.

## SQL Server joins vs MongoDB $lookup
SQL joins operate on relational tables and use declared keys and constraints. MongoDB $lookup combines documents from separate collections; it is useful when references are maintained separately. For frequently read, tightly related data, embedding can reduce lookup work, but can duplicate data and complicate updates.
