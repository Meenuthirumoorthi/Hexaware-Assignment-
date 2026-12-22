# Logistics Shipment Analysis

# Join and Subquery Selection Note – Logistics Shipment Analysis

## Join choices
- INNER JOIN: use when only matching shipment, carrier, and hub records are required (Q1).
- LEFT JOIN: use when every hub or shipment must remain visible even without a match (Q2, Q4, Q5).
- Self JOIN: use to connect an employee to another employee acting as supervisor (Q3).
- NOT EXISTS: performs relational division to find customers who have shipped to every hub (Q6).

## Subquery choices
- ANY: compares a carrier's average delay with at least one carrier-level average.
- ALL: requires a shipping cost to exceed every non-NULL cost in the selected hub.
- Nested subquery: finds the second-highest distinct shipping cost within each hub.

## Subquery rewritten as a join
Q9 uses EXISTS and Q10 uses INNER JOIN with DISTINCT. EXISTS expresses the business question “does at least one shipment exist?” directly and avoids duplicate customer rows by design. The JOIN form is useful when columns from both tables are needed, but may produce duplicates and require DISTINCT.

## MongoDB embedding vs $lookup
Embedding is suitable when related event data is small, usually read with its parent, and updated together. Use $lookup when related data is large, shared across documents, or needs independent updates. Index the foreign join field (for example, deliveryEvents.shipmentId).
