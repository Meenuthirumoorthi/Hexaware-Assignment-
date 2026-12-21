# Day 6 – SQL Server 2025 and MongoDB 8.0

## Set 3 – Telecom Usage and Billing Reporting

Telecom usage and billing reports across subscribers, plans, call records and invoices. As-of date: **2026-12-21**.

## 1. SQL reporting queries and expected results

The following tables show the expected result sets produced by the corresponding queries in `reports.sql`. Column names and values are retained from the supplied expected-output document.

### Q1. Total call minutes per plan

| plan_name | active_callers | total_call_minutes |
| --- | --- | --- |
| Smart 399 | 4 | 990 |
| Ultra 699 | 2 | 900 |
| Max 999 | 2 | 900 |
| Basic 199 | 2 | 240 |

### Q2. Subscribers exceeding their monthly data limit

| subscriber_id | full_name | plan_name | limit_gb | used_gb | excess_gb |
| --- | --- | --- | --- | --- | --- |
| 9 | Vikram Arora | Max 999 | 150.00 | 160.00 | 10.00 |
| 7 | Rohan Malhotra | Ultra 699 | 75.00 | 80.00 | 5.00 |
| 1 | Aarav Rao | Smart 399 | 30.00 | 34.00 | 4.00 |
| 3 | Karan Shetty | Basic 199 | 10.00 | 12.00 | 2.00 |

### Q3. Month-wise revenue

| revenue_month | invoice_count | total_billed_revenue | collected_revenue |
| --- | --- | --- | --- |
| 2026-10 | 3 | 2,097.00 | 2,097.00 |
| 2026-11 | 3 | 1,447.00 | 399.00 |
| 2026-12 | 10 | 5,870.00 | 4,193.00 |

### Q4. Invoices overdue by more than 15 days

| invoice_id | full_name | circle | due_date | days_overdue | total_amount |
| --- | --- | --- | --- | --- | --- |
| 105 | Karan Shetty | Karnataka | 2026-11-15 | 36 | 249.00 |
| 106 | Rohan Malhotra | Delhi | 2026-11-20 | 31 | 799.00 |
| 109 | Karan Shetty | Karnataka | 2026-12-01 | 20 | 279.00 |

### Q5. Subscribers with no usage

| subscriber_id | full_name | msisdn | circle | status |
| --- | --- | --- | --- | --- |
| 11 | Manoj Nair | 9820000011 | Maharashtra | Suspended |
| 12 | Isha Bhatia | 9811000012 | Delhi | Inactive |

### Q6. Average revenue per user (ARPU) by circle

| circle | total_subscribers | total_circle_revenue | arpu |
| --- | --- | --- | --- |
| Karnataka | 4 | 3,622.00 | 905.50 |
| Delhi | 4 | 3,196.00 | 799.00 |
| Maharashtra | 4 | 2,596.00 | 649.00 |

### Q7. Plan popularity

| plan_name | monthly_fee | subscriber_count | share_pct |
| --- | --- | --- | --- |
| Smart 399 | 399.00 | 4 | 33.33% |
| Basic 199 | 199.00 | 3 | 25.00% |
| Ultra 699 | 699.00 | 3 | 25.00% |
| Max 999 | 999.00 | 2 | 16.67% |

### Q8. Top-10 data consumers

| subscriber_id | full_name | circle | plan_name | total_data_gb |
| --- | --- | --- | --- | --- |
| 9 | Vikram Arora | Delhi | Max 999 | 160.00 |
| 5 | Siddharth Jain | Maharashtra | Max 999 | 120.00 |
| 7 | Rohan Malhotra | Delhi | Ultra 699 | 80.00 |
| 2 | Diya Menon | Karnataka | Ultra 699 | 60.00 |
| 1 | Aarav Rao | Karnataka | Smart 399 | 34.00 |
| 8 | Tanya Kapoor | Delhi | Smart 399 | 25.00 |
| 4 | Nisha Kulkarni | Maharashtra | Smart 399 | 22.00 |
| 3 | Karan Shetty | Karnataka | Basic 199 | 12.00 |
| 10 | Sneha Verma | Karnataka | Smart 399 | 10.00 |
| 6 | Pooja Patil | Maharashtra | Basic 199 | 6.00 |

## 2. Functions and customer-friendly / formatted output

Formatted invoice numbers and due-date status using string functions, DATEDIFF and CASE

| id | formatted_invoice_no | full_name | due_date | amount | due_date_status |
| --- | --- | --- | --- | --- | --- |
| 110 | INV-MAH-202612-0110 | Nisha Kulkarni | 2026-12-15 | 399.00 | Paid |
| 111 | INV-MAH-202612-0111 | Siddharth Jain | 2026-12-15 | 999.00 | Paid |
| 112 | INV-MAH-202612-0112 | Pooja Patil | 2026-12-18 | 199.00 | Overdue (3 days) |
| 113 | INV-DEL-202612-0113 | Rohan Malhotra | 2026-12-15 | 799.00 | Paid |
| 114 | INV-DEL-202612-0114 | Tanya Kapoor | 2026-12-15 | 399.00 | Paid |
| 115 | INV-DEL-202612-0115 | Vikram Arora | 2026-12-28 | 1,199.00 | Due in 7 days |
| 116 | INV-KAR-202612-0116 | Sneha Verma | 2026-12-15 | 399.00 | Paid |

## 3. NULL behaviour in SUM and AVG

When subscribers are LEFT JOINed to call records, subscribers with no usage rows have NULL aggregate values. `SUM` ignores NULL values. `AVG(raw_sum_minutes)` excludes subscribers whose aggregate is NULL, while `AVG(COALESCE(raw_sum_minutes, 0))` treats missing usage as zero and includes all subscribers in the denominator.

| Explanation Using Subscribers 11 (Manoj) and 12 (Isha) with Zero Call Records When subscribers are LEFT JOINed to call_records, Subscribers 11 & 12 yield NULL for SUM(cr.duration_minutes) (total non-null call minutes = 3,030 across 10 active callers). • SUM ignores NULLs and returns 3,030 minutes. • AVG(raw_sum_minutes) ignores the 2 NULL rows and divides by 10 active callers -> 303.00 min (overstates per-subscriber usage!). • AVG(COALESCE(raw_sum_minutes, 0)) converts missing-usage subscribers to 0 and divides by all 12 subscribers -> 252.50 min (accurate fleet average). |
| --- |

## 4. MongoDB aggregation pipelines and expected results

The three pipelines operate on the `usage_events` collection created by `reports.js`.

| total_subscribers | active_subs_counted | sum_ignoring_nulls | avg_excluding_null_subs | avg_including_all_12_subs |
| --- | --- | --- | --- | --- |
| 12 | 10 | 3030 | 303.00 | 252.50 |

## Deliverables in this folder

- `reports.sql` – SQL schema, sample data and reporting queries.
- `reports.js` – MongoDB sample data and three aggregation pipelines.
- This Markdown file – query purposes, expected result sets and required explanations.

> **Execution note:** These are expected results documented from the supplied expected-output document and scripts. Run the SQL and MongoDB scripts in the target environments to verify the actual outputs before final submission.
