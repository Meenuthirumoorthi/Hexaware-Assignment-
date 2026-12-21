-- ============================================================================
-- Day 6 - Set 3: Telecom Usage and Billing Reporting (SQL Server 2025 / 2022+)
-- File: reports.sql
-- Purpose:
--   Self-contained setup (plans, subscribers, call_records, invoices)
--   + 8 Telecom Queries (Task 1)
--   + Formatted invoice numbers & due-date status (Task 2)
--   + NULL effect on SUM and AVG with missing-usage subscribers (Task 3)
-- ============================================================================

IF DB_ID('Day6_TelecomDB') IS NULL
BEGIN
    CREATE DATABASE Day6_TelecomDB;
END
GO

USE Day6_TelecomDB;
GO

IF OBJECT_ID('dbo.invoices', 'U') IS NOT NULL DROP TABLE dbo.invoices;
IF OBJECT_ID('dbo.call_records', 'U') IS NOT NULL DROP TABLE dbo.call_records;
IF OBJECT_ID('dbo.subscribers', 'U') IS NOT NULL DROP TABLE dbo.subscribers;
IF OBJECT_ID('dbo.plans', 'U') IS NOT NULL DROP TABLE dbo.plans;
GO

CREATE TABLE dbo.plans (
    plan_id               INT PRIMARY KEY,
    plan_name             VARCHAR(60)   NOT NULL,
    monthly_fee           DECIMAL(10,2) NOT NULL,
    monthly_data_limit_gb DECIMAL(8,2)  NOT NULL
);

CREATE TABLE dbo.subscribers (
    subscriber_id INT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    msisdn        VARCHAR(15)  NOT NULL UNIQUE,
    circle        VARCHAR(40)  NOT NULL,
    circle_code   VARCHAR(4)   NOT NULL,
    plan_id       INT          NOT NULL REFERENCES dbo.plans(plan_id),
    status        VARCHAR(20)  NOT NULL
);

CREATE TABLE dbo.call_records (
    record_id        INT IDENTITY(1,1) PRIMARY KEY,
    subscriber_id    INT           NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    record_date      DATE          NOT NULL,
    duration_minutes INT           NOT NULL,
    data_mb          DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.invoices (
    invoice_id     INT PRIMARY KEY,
    subscriber_id  INT           NOT NULL REFERENCES dbo.subscribers(subscriber_id),
    billing_month  DATE          NOT NULL, -- 1st of billing month
    due_date       DATE          NOT NULL,
    total_amount   DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20)   NOT NULL
);
GO

INSERT INTO dbo.plans VALUES
(1, 'Basic 199', 199.00,  10.00),
(2, 'Smart 399', 399.00,  30.00),
(3, 'Ultra 699', 699.00,  75.00),
(4, 'Max 999',   999.00, 150.00);

-- 12 Subscribers across 3 circles; Subscribers 11 & 12 have NO usage records
INSERT INTO dbo.subscribers VALUES
(1,  'Aarav Rao',      '9845000001', 'Karnataka',   'KAR', 2, 'Active'),
(2,  'Diya Menon',     '9845000002', 'Karnataka',   'KAR', 3, 'Active'),
(3,  'Karan Shetty',   '9845000003', 'Karnataka',   'KAR', 1, 'Active'),
(4,  'Nisha Kulkarni', '9820000004', 'Maharashtra', 'MAH', 2, 'Active'),
(5,  'Siddharth Jain', '9820000005', 'Maharashtra', 'MAH', 4, 'Active'),
(6,  'Pooja Patil',    '9820000006', 'Maharashtra', 'MAH', 1, 'Active'),
(7,  'Rohan Malhotra', '9811000007', 'Delhi',       'DEL', 3, 'Active'),
(8,  'Tanya Kapoor',   '9811000008', 'Delhi',       'DEL', 2, 'Active'),
(9,  'Vikram Arora',   '9811000009', 'Delhi',       'DEL', 4, 'Active'),
(10, 'Sneha Verma',    '9845000010', 'Karnataka',   'KAR', 2, 'Active'),
(11, 'Manoj Nair',     '9820000011', 'Maharashtra', 'MAH', 1, 'Suspended'), -- No usage
(12, 'Isha Bhatia',    '9811000012', 'Delhi',       'DEL', 3, 'Inactive');  -- No usage

-- December 2026 usage records (1 GB = 1024 MB)
INSERT INTO dbo.call_records (subscriber_id, record_date, duration_minutes, data_mb) VALUES
(1,  '2026-12-02', 220,  18432.00), -- 18 GB
(1,  '2026-12-10', 180,  16384.00), -- 16 GB -> total 34 GB (> 30 GB Smart 399)
(2,  '2026-12-04', 310,  40960.00), -- 40 GB
(2,  '2026-12-14', 240,  20480.00), -- 20 GB -> total 60 GB (<= 75 GB)
(3,  '2026-12-03',  95,   7168.00), -- 7 GB
(3,  '2026-12-12',  65,   5120.00), -- 5 GB -> total 12 GB (> 10 GB Basic 199)
(4,  '2026-12-05', 260,  22528.00), -- 22 GB (<= 30 GB)
(5,  '2026-12-07', 410, 122880.00), -- 120 GB (<= 150 GB)
(6,  '2026-12-08',  80,   6144.00), -- 6 GB (<= 10 GB)
(7,  '2026-12-09', 350,  81920.00), -- 80 GB (> 75 GB Ultra 699)
(8,  '2026-12-11', 190,  25600.00), -- 25 GB (<= 30 GB)
(9,  '2026-12-15', 490, 163840.00), -- 160 GB (> 150 GB Max 999)
(10, '2026-12-16', 140,  10240.00); -- 10 GB (<= 30 GB)

-- Invoices across Oct, Nov, Dec 2026 (Report date = 2026-12-21)
INSERT INTO dbo.invoices VALUES
(101, 1,  '2026-10-01', '2026-10-15', 399.00, 'Paid'),
(102, 2,  '2026-10-01', '2026-10-15', 699.00, 'Paid'),
(103, 5,  '2026-10-01', '2026-10-15', 999.00, 'Paid'),
(104, 1,  '2026-11-01', '2026-11-15', 399.00, 'Paid'),
(105, 3,  '2026-11-01', '2026-11-15', 249.00, 'Unpaid'), -- overdue 36 days
(106, 7,  '2026-11-01', '2026-11-20', 799.00, 'Unpaid'), -- overdue 31 days
(107, 1,  '2026-12-01', '2026-12-15', 499.00, 'Paid'),
(108, 2,  '2026-12-01', '2026-12-15', 699.00, 'Paid'),
(109, 3,  '2026-12-01', '2026-12-01', 279.00, 'Unpaid'), -- overdue 20 days
(110, 4,  '2026-12-01', '2026-12-15', 399.00, 'Paid'),
(111, 5,  '2026-12-01', '2026-12-15', 999.00, 'Paid'),
(112, 6,  '2026-12-01', '2026-12-18', 199.00, 'Unpaid'), -- overdue 3 days (<= 15)
(113, 7,  '2026-12-01', '2026-12-15', 799.00, 'Paid'),
(114, 8,  '2026-12-01', '2026-12-15', 399.00, 'Paid'),
(115, 9,  '2026-12-01', '2026-12-28', 1199.00,'Unpaid'), -- not yet due
(116, 10, '2026-12-01', '2026-12-15', 399.00, 'Paid');
GO

-- ============================================================================
-- TASK 1: EIGHT TELECOM QUERIES (Reference Date = 2026-12-21)
-- ============================================================================
DECLARE @ReportDate DATE = '2026-12-21';

-- Q1. Total call minutes per plan
SELECT
    pl.plan_name,
    COUNT(DISTINCT s.subscriber_id)             AS active_callers,
    ISNULL(SUM(cr.duration_minutes), 0)         AS total_call_minutes
FROM dbo.plans pl
LEFT JOIN dbo.subscribers s   ON pl.plan_id       = s.plan_id
LEFT JOIN dbo.call_records cr ON s.subscriber_id  = cr.subscriber_id
GROUP BY pl.plan_name
ORDER BY total_call_minutes DESC;

-- Q2. Subscribers exceeding their monthly data limit
SELECT
    s.subscriber_id,
    s.full_name,
    pl.plan_name,
    pl.monthly_data_limit_gb,
    ROUND(SUM(cr.data_mb) / 1024.0, 2)          AS used_data_gb,
    ROUND((SUM(cr.data_mb) / 1024.0) - pl.monthly_data_limit_gb, 2) AS excess_gb
FROM dbo.subscribers s
INNER JOIN dbo.plans pl        ON s.plan_id       = pl.plan_id
INNER JOIN dbo.call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.full_name, pl.plan_name, pl.monthly_data_limit_gb
HAVING (SUM(cr.data_mb) / 1024.0) > pl.monthly_data_limit_gb
ORDER BY excess_gb DESC;

-- Q3. Month-wise revenue
SELECT
    FORMAT(billing_month, 'yyyy-MM')            AS revenue_month,
    COUNT(invoice_id)                           AS invoice_count,
    SUM(total_amount)                           AS total_billed_revenue,
    SUM(CASE WHEN payment_status = 'Paid' THEN total_amount ELSE 0 END) AS collected_revenue
FROM dbo.invoices
GROUP BY FORMAT(billing_month, 'yyyy-MM')
ORDER BY revenue_month ASC;

-- Q4. Invoices overdue by more than 15 days
SELECT
    i.invoice_id,
    s.full_name,
    s.circle,
    i.due_date,
    DATEDIFF(DAY, i.due_date, @ReportDate)      AS days_overdue,
    i.total_amount
FROM dbo.invoices i
INNER JOIN dbo.subscribers s ON i.subscriber_id = s.subscriber_id
WHERE i.payment_status <> 'Paid'
  AND DATEDIFF(DAY, i.due_date, @ReportDate) > 15
ORDER BY days_overdue DESC;

-- Q5. Subscribers with no usage
SELECT
    s.subscriber_id,
    s.full_name,
    s.msisdn,
    s.circle,
    s.status
FROM dbo.subscribers s
LEFT JOIN dbo.call_records cr ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL
ORDER BY s.subscriber_id;

-- Q6. Average Revenue Per User (ARPU) by circle (based on all billed invoices across circle subscribers)
SELECT
    s.circle,
    COUNT(DISTINCT s.subscriber_id)             AS total_subscribers,
    ISNULL(SUM(i.total_amount), 0.00)           AS total_circle_revenue,
    ROUND(ISNULL(SUM(i.total_amount), 0.00) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM dbo.subscribers s
LEFT JOIN dbo.invoices i ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- Q7. Plan popularity
SELECT
    pl.plan_name,
    pl.monthly_fee,
    COUNT(s.subscriber_id)                      AS subscriber_count,
    ROUND(100.0 * COUNT(s.subscriber_id) / SUM(COUNT(s.subscriber_id)) OVER (), 2) AS share_pct
FROM dbo.plans pl
LEFT JOIN dbo.subscribers s ON pl.plan_id = s.plan_id
GROUP BY pl.plan_name, pl.monthly_fee
ORDER BY subscriber_count DESC, pl.monthly_fee ASC;

-- Q8. Top-10 data consumers
SELECT TOP 10
    s.subscriber_id,
    s.full_name,
    s.circle,
    pl.plan_name,
    ROUND(SUM(cr.data_mb) / 1024.0, 2)          AS total_data_gb
FROM dbo.subscribers s
INNER JOIN dbo.plans pl        ON s.plan_id       = pl.plan_id
INNER JOIN dbo.call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.full_name, s.circle, pl.plan_name
ORDER BY total_data_gb DESC, s.subscriber_id ASC;
GO

-- ============================================================================
-- TASK 2: FORMATTED INVOICE NUMBERS & DUE-DATE STATUS
-- ============================================================================
DECLARE @AsOf DATE = '2026-12-21';

SELECT
    i.invoice_id,
    CONCAT(
        'INV-',
        UPPER(s.circle_code), '-',
        FORMAT(i.billing_month, 'yyyyMM'), '-',
        RIGHT(CONCAT('0000', i.invoice_id), 4)
    )                                           AS formatted_invoice_no,
    s.full_name,
    i.due_date,
    i.total_amount,
    CASE
        WHEN i.payment_status = 'Paid' THEN 'Paid'
        WHEN DATEDIFF(DAY, i.due_date, @AsOf) > 15 THEN
            CONCAT('Overdue (', DATEDIFF(DAY, i.due_date, @AsOf), ' days - Critical)')
        WHEN DATEDIFF(DAY, i.due_date, @AsOf) > 0 THEN
            CONCAT('Overdue (', DATEDIFF(DAY, i.due_date, @AsOf), ' days)')
        ELSE CONCAT('Due in ', ABS(DATEDIFF(DAY, i.due_date, @AsOf)), ' days')
    END                                         AS due_date_status
FROM dbo.invoices i
INNER JOIN dbo.subscribers s ON i.subscriber_id = s.subscriber_id
ORDER BY i.invoice_id;
GO

-- ============================================================================
-- TASK 3: EFFECT OF NULL ON SUM AND AVG (Subscribers with Missing Usage Rows)
-- ============================================================================
WITH PerSubscriberUsage AS (
    SELECT
        s.subscriber_id,
        SUM(cr.duration_minutes)                AS raw_sum_minutes,             -- NULL for Subscribers 11 & 12
        COALESCE(SUM(cr.duration_minutes), 0)   AS zero_filled_sum_minutes
    FROM dbo.subscribers s
    LEFT JOIN dbo.call_records cr ON s.subscriber_id = cr.subscriber_id
    GROUP BY s.subscriber_id
)
SELECT
    COUNT(*)                                    AS total_subscribers,
    COUNT(raw_sum_minutes)                      AS active_subscribers_counted,
    SUM(raw_sum_minutes)                        AS sum_ignoring_nulls,
    ROUND(AVG(CAST(raw_sum_minutes AS DECIMAL(10,2))), 2)         AS avg_excluding_zero_usage_subs,
    ROUND(AVG(CAST(zero_filled_sum_minutes AS DECIMAL(10,2))), 2) AS avg_including_all_12_subs
FROM PerSubscriberUsage;
GO
