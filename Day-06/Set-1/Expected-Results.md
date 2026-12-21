# Day 6 – SQL Server 2025 and MongoDB 8.0

## Set 1 – Retail Sales Reporting

Retail sales team reporting across orders, order items, customers and products. Reference date: **2026-12-21**.

## 1. SQL reporting queries and expected results

The following tables show the expected result sets produced by the corresponding queries in `reports.sql`. Column names and values are retained from the supplied expected-output document.

### Q1. Top-5 products by revenue

| product_id | product_name | category | units_sold | total_revenue |
| --- | --- | --- | --- | --- |
| 103 | Mechanical Keyboard | Electronics | 5 | 22,500.00 |
| 101 | Wireless Earbuds Pro | Electronics | 5 | 17,500.00 |
| 107 | Running Sneakers | Apparel | 3 | 9,600.00 |
| 102 | USB-C Fast Charger 65W | Electronics | 3 | 5,400.00 |
| 105 | Cold-Pressed Olive Oil | Groceries | 4 | 4,800.00 |

### Q2. Month-wise sales

| sales_month | total_orders | total_units | monthly_revenue |
| --- | --- | --- | --- |
| 2026-10 | 3 | 7 | 19,700.00 |
| 2026-11 | 5 | 12 | 31,700.00 |
| 2026-12 | 4 | 12 | 17,800.00 |

### Q3. Customers with more than three orders (HAVING)

| customer_id | full_name | city | order_count | lifetime_spend |
| --- | --- | --- | --- | --- |
| 1 | Aarav Mehta | Bengaluru | 4 | 16,900.00 |
| 2 | Priya Sharma | Mumbai | 4 | 24,500.00 |

### Q4. Average basket value per city

| city | order_count | avg_basket_value |
| --- | --- | --- |
| Delhi | 1 | 9,000.00 |
| Mumbai | 5 | 6,190.00 |
| Bengaluru | 5 | 5,200.00 |
| Hyderabad | 1 | 3,250.00 |

### Q5. Orders without payment (LEFT JOIN)

| order_id | customer_name | order_date | order_status | order_amount |
| --- | --- | --- | --- | --- |
| 1004 | Aarav Mehta | 2026-12-03 | Pending | 1,700.00 |
| 1010 | Sneha Kulkarni | 2026-11-22 | Pending | 9,000.00 |

### Q6. Customers with no orders

| customer_id | full_name | city | email |
| --- | --- | --- | --- |
| 7 | Kiran Das | Delhi | kiran@mail.com |
| 8 | Meera Iyer | Chennai | meera@mail.com |

### Q7. Product-category revenue share

| category | category_revenue | revenue_share_pct |
| --- | --- | --- |
| Electronics | 45,400.00 | 65.61% |
| Apparel | 11,700.00 | 16.91% |
| Groceries | 9,550.00 | 13.80% |
| Home | 2,550.00 | 3.68% |

### Q8. Day with the highest sales

| order_date | orders_count | daily_revenue |
| --- | --- | --- |
| 2026-11-22 | 3 | 24,000.00 |

## 2. Functions and customer-friendly / formatted output

Customer-friendly output using UPPER, CONCAT, DATEDIFF, FORMAT and ROUND

| order_id | customer_friendly_summary |
| --- | --- |
| 1001 | AARAV MEHTA (BENGALURU) - Ordered 05-Oct-2026 [77 days ago] \| Bill: INR 8,900.00 |
| 1002 | AARAV MEHTA (BENGALURU) - Ordered 18-Oct-2026 [64 days ago] \| Bill: INR 1,800.00 |
| 1003 | AARAV MEHTA (BENGALURU) - Ordered 12-Nov-2026 [39 days ago] \| Bill: INR 4,500.00 |
| 1004 | AARAV MEHTA (BENGALURU) - Ordered 03-Dec-2026 [18 days ago] \| Bill: INR 1,700.00 |
| 1005 | PRIYA SHARMA (MUMBAI) - Ordered 09-Oct-2026 [73 days ago] \| Bill: INR 9,000.00 |
| 1006 | PRIYA SHARMA (MUMBAI) - Ordered 04-Nov-2026 [47 days ago] \| Bill: INR 3,200.00 |

## 3. NULL behaviour in COUNT and AVG

The example uses `dbo.products.discount_pct`. `COUNT(*)` counts every row, including rows where the selected column is NULL. `COUNT(discount_pct)` counts only non-NULL values. `AVG(discount_pct)` ignores NULL values. Replacing NULL with zero using `ISNULL` changes the denominator and therefore changes the average.

| Explanation using dbo.products (discount_pct column) Out of 8 products in dbo.products, 3 have discount_pct = NULL (items 102, 104, 106) and 5 have numeric values (10, 5, 15, 20, 0; sum = 50). • COUNT(*) returns 8 because it counts every row regardless of NULLs. • COUNT(discount_pct) returns 5 because column-scoped aggregates skip NULL rows. • AVG(discount_pct) returns 10.00 (50 / 5) by ignoring NULLs, whereas AVG(ISNULL(discount_pct, 0)) returns 6.25 (50 / 8) by treating missing discounts as 0%. |
| --- |

| total_products | non_null_discounts | null_discounts | avg_ignoring_nulls | avg_treating_null_as_zero |
| --- | --- | --- | --- | --- |
| 8 | 5 | 3 | 10.00 | 6.25 |

## 4. MongoDB aggregation pipelines and expected results

The three pipelines are implemented in `reports.js` against `day6_retail_sales_db.retail_orders`. They return month-wise sales, top-5 products by revenue and average basket value by city.

| Pipeline | MongoDB Stages Used | Returned Output Summary |
| --- | --- | --- |
| 1. Month-wise Sales | $match -> $unwind -> $group -> $project -> $sort | 2026-10: 3 orders, 19,700.00 \| 2026-11: 5 orders, 31,700.00 \| 2026-12: 4 orders, 17,800.00 |
| 2. Top-5 Products | $match -> $unwind -> $group -> $project -> $sort -> $limit 5 | 103 Mechanical Keyboard (22,500.00) \| 101 Wireless Earbuds Pro (17,500.00) \| 107 Running Sneakers (9,600.00) \| 102 USB-C Fast Charger 65W (5,400.00) \| 105 Cold-Pressed Olive Oil (4,800.00) |
| 3. Avg Basket / City | $match -> $addFields -> $group -> $project -> $sort | Delhi: 9,000.00 (1) \| Mumbai: 6,190.00 (5) \| Bengaluru: 5,200.00 (5) \| Hyderabad: 3,250.00 (1) |

## Deliverables in this folder

- `reports.sql` – SQL schema, sample data and reporting queries.
- `reports.js` – MongoDB sample data and three aggregation pipelines.
- This Markdown file – query purposes, expected result sets and required explanations.

> **Execution note:** These are expected results documented from the supplied expected-output document and scripts. Run the SQL and MongoDB scripts in the target environments to verify the actual outputs before final submission.
