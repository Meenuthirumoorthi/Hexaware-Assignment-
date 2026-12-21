# Day 6 – SQL Server 2025 and MongoDB 8.0

## Set 2 – Insurance Policy Reporting

Insurance policy administration reporting across policies, customers, premiums and claims. As-of date: **2026-12-21**.

## 1. SQL reporting queries and expected results

The following tables show the expected result sets produced by the corresponding queries in `reports.sql`. Column names and values are retained from the supplied expected-output document.

### Q1. Policies expiring in the next 30 days

| policy_number | customer_name | product_name | end_date | days_to_expiry |
| --- | --- | --- | --- | --- |
| POL-HLTH-100123 | Rajesh Nair | Health Shield | 2027-01-05 | 15 |
| POL-HLTH-100456 | Kavita Deshmukh | Health Shield | 2027-01-09 | 19 |
| POL-HLTH-100789 | Meenakshi Rao | Health Shield | 2027-01-17 | 27 |

### Q2. Premium collected per product

| product_name | policy_count | total_premium_collected |
| --- | --- | --- |
| Term Life | 3 | 88,000.00 |
| Health Shield | 3 | 78,000.00 |
| Motor Secure | 3 | 36,000.00 |
| Home Protect | 1 | 15,000.00 |

### Q3. Customers with more than one active policy

| customer_id | full_name | city | active_policy_count |
| --- | --- | --- | --- |
| 1 | Rajesh Nair | Mumbai | 2 |
| 2 | Kavita Deshmukh | Pune | 2 |
| 3 | Suresh Iyer | Chennai | 2 |

### Q4. Claim ratio per product

| product_name | total_premium | total_claims_approved | claim_ratio_pct |
| --- | --- | --- | --- |
| Health Shield | 78,000.00 | 54,000.00 | 69.23% |
| Home Protect | 15,000.00 | 6,000.00 | 40.00% |
| Motor Secure | 36,000.00 | 7,500.00 | 20.83% |
| Term Life | 88,000.00 | 0.00 | 0.00% |

### Q5. Policies without claims

| policy_number | customer_name | product_name | status |
| --- | --- | --- | --- |
| POL-LIFE-100345 | Kavita Deshmukh | Term Life | Active |
| POL-LIFE-100678 | Suresh Iyer | Term Life | Active |
| POL-MOTR-100890 | Ankit Verma | Motor Secure | Active |
| POL-LIFE-100901 | Pooja Kulkarni | Term Life | Active |
| POL-MOTR-100999 | Harish Menon | Motor Secure | Expired |

### Q6. Average premium by customer age band

| age_band | policy_count | avg_premium |
| --- | --- | --- |
| 18-30 | 3 | 15,333.33 |
| 31-45 | 3 | 23,333.33 |
| 46-60 | 3 | 21,666.67 |
| 60+ | 1 | 36,000.00 |

### Q7. Monthly new policies

| policy_month | new_policies | initial_premium |
| --- | --- | --- |
| 2025-11 | 1 | 10,000.00 |
| 2026-01 | 2 | 60,000.00 |
| 2026-10 | 3 | 66,000.00 |
| 2026-11 | 2 | 27,000.00 |
| 2026-12 | 2 | 54,000.00 |

### Q8. Top-5 agents by premium collected

| agent_code | agent_name | region | policies_sold | total_premium |
| --- | --- | --- | --- | --- |
| AG-103 | Deepak Pillai | South | 2 | 64,000.00 |
| AG-101 | Neha Kapoor | West | 2 | 50,000.00 |
| AG-105 | Sanjay Kulkarni | West | 2 | 46,000.00 |
| AG-102 | Arjun Malhotra | North | 2 | 26,000.00 |
| AG-106 | Tanya Bose | North | 1 | 16,000.00 |

## 2. Functions and customer-friendly / formatted output

Policy age bands and masked policy numbers using DATEADD, DATEDIFF, CASE and string functions

| id | masked_policy_number | customer_name | age | policy_age_band | reminder_dt | renewal_status |
| --- | --- | --- | --- | --- | --- | --- |
| 101 | POL-*******0123 | RAJESH NAIR | 27 | 18-30 (Young Adult) | 2026-12-06 | Renewal Due Soon |
| 102 | POL-*******0234 | RAJESH NAIR | 27 | 18-30 (Young Adult) | 2027-10-12 | In Force |
| 103 | POL-*******0345 | KAVITA DESHMUKH | 40 | 31-45 (Mid-Career) | 2027-09-17 | In Force |
| 104 | POL-*******0456 | KAVITA DESHMUKH | 40 | 31-45 (Mid-Career) | 2026-12-10 | Renewal Due Soon |
| 105 | POL-*******0567 | SURESH IYER | 54 | 46-60 (Pre-Retire) | 2027-10-20 | In Force |
| 106 | POL-*******0678 | SURESH IYER | 54 | 46-60 (Pre-Retire) | 2027-10-31 | In Force |

## 3. Difference between WHERE and HAVING

The example uses the query for customers with more than one active policy. `WHERE` filters individual policy rows before grouping (for example, it excludes policies whose status is not Active). `HAVING` filters grouped results after aggregation (for example, it retains customers whose active-policy count is greater than one).

| Illustrated via Query 3 (Customers with > 1 Active Policy) • WHERE filters individual rows BEFORE grouping occurs. In Query 3, WHERE p.status = 'Active' removes expired policy 110 before any customer counts are computed. • HAVING filters entire groups AFTER GROUP BY and aggregate functions are evaluated. In Query 3, HAVING COUNT(p.policy_id) > 1 keeps only customers with at least 2 active policies (Rajesh, Kavita, Suresh), dropping single-policy customers (Meenakshi, Ankit, Pooja). |
| --- |

## 4. MongoDB aggregation pipelines and expected results

The three pipelines operate on the `claims_notes` collection created by `reports.js`.

| Pipeline | Expected Output (from reports.js seed dataset) |
| --- | --- |
| 1. Claims per Status | Settled: 6 (82,000) \| InReview: 2 (0) \| Approved: 1 (6,000) \| Rejected: 1 (0) |
| 2. Avg Settlement Time | Collision: 5.00 days (2 settled) \| Water Damage: 8.00 days (1 settled) \| Hospitalization: 10.00 days (3 settled) |
| 3. Top 3 Damage Categories | Hospitalization: 3 (54,000) \| Collision: 3 (17,000) \| Water Damage: 2 (17,000) |

## Deliverables in this folder

- `reports.sql` – SQL schema, sample data and reporting queries.
- `reports.js` – MongoDB sample data and three aggregation pipelines.
- This Markdown file – query purposes, expected result sets and required explanations.

> **Execution note:** These are expected results documented from the supplied expected-output document and scripts. Run the SQL and MongoDB scripts in the target environments to verify the actual outputs before final submission.
