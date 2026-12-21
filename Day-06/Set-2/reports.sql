-- ============================================================================
-- Day 6 - Set 2: Insurance Policy Reporting (SQL Server 2025 / 2022+)
-- File: reports.sql
-- Purpose:
--   Self-contained setup (customers, agents, policies, premiums, claims)
--   + 8 Management Queries (Task 1)
--   + DATEADD, DATEDIFF, CASE & string masking (Task 2)
--   + WHERE vs HAVING contrast query (Task 3)
-- ============================================================================

IF DB_ID('Day6_InsuranceDB') IS NULL
BEGIN
    CREATE DATABASE Day6_InsuranceDB;
END
GO

USE Day6_InsuranceDB;
GO

IF OBJECT_ID('dbo.claims', 'U') IS NOT NULL DROP TABLE dbo.claims;
IF OBJECT_ID('dbo.premiums', 'U') IS NOT NULL DROP TABLE dbo.premiums;
IF OBJECT_ID('dbo.policies', 'U') IS NOT NULL DROP TABLE dbo.policies;
IF OBJECT_ID('dbo.agents', 'U') IS NOT NULL DROP TABLE dbo.agents;
IF OBJECT_ID('dbo.customers', 'U') IS NOT NULL DROP TABLE dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id   INT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    date_of_birth DATE         NOT NULL,
    city          VARCHAR(60)  NOT NULL
);

CREATE TABLE dbo.agents (
    agent_id      INT PRIMARY KEY,
    agent_code    VARCHAR(15)  NOT NULL,
    agent_name    VARCHAR(100) NOT NULL,
    region        VARCHAR(40)  NOT NULL
);

CREATE TABLE dbo.policies (
    policy_id     INT PRIMARY KEY,
    policy_number VARCHAR(20)  NOT NULL UNIQUE,
    customer_id   INT          NOT NULL REFERENCES dbo.customers(customer_id),
    agent_id      INT          NOT NULL REFERENCES dbo.agents(agent_id),
    product_name  VARCHAR(60)  NOT NULL,
    start_date    DATE         NOT NULL,
    end_date      DATE         NOT NULL,
    status        VARCHAR(20)  NOT NULL
);

CREATE TABLE dbo.premiums (
    premium_id    INT PRIMARY KEY,
    policy_id     INT           NOT NULL REFERENCES dbo.policies(policy_id),
    payment_date  DATE          NOT NULL,
    amount_paid   DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.claims (
    claim_id        INT PRIMARY KEY,
    policy_id       INT           NOT NULL REFERENCES dbo.policies(policy_id),
    claim_date      DATE          NOT NULL,
    claimed_amount  DECIMAL(12,2) NOT NULL,
    approved_amount DECIMAL(12,2) NOT NULL,
    claim_status    VARCHAR(20)   NOT NULL
);
GO

INSERT INTO dbo.customers VALUES
(1, 'Rajesh Nair',    '1999-05-14', 'Mumbai'),     -- Age 27 (18-30)
(2, 'Kavita Deshmukh','1986-08-22', 'Pune'),       -- Age 40 (31-45)
(3, 'Suresh Iyer',    '1972-03-10', 'Chennai'),    -- Age 54 (46-60)
(4, 'Meenakshi Rao',  '1960-11-02', 'Bengaluru'),  -- Age 66 (60+)
(5, 'Ankit Verma',    '1994-01-19', 'Delhi'),      -- Age 32 (31-45)
(6, 'Pooja Kulkarni', '2001-07-08', 'Hyderabad'),  -- Age 25 (18-30)
(7, 'Harish Menon',   '1978-09-29', 'Kochi');      -- Age 48 (46-60)

INSERT INTO dbo.agents VALUES
(1, 'AG-101', 'Neha Kapoor',    'West'),
(2, 'AG-102', 'Arjun Malhotra', 'North'),
(3, 'AG-103', 'Deepak Pillai',  'South'),
(4, 'AG-104', 'Ritika Sen',     'East'),
(5, 'AG-105', 'Sanjay Kulkarni','West'),
(6, 'AG-106', 'Tanya Bose',     'North');

-- Report reference date: 2026-12-21
INSERT INTO dbo.policies VALUES
(101, 'POL-HLTH-100123', 1, 1, 'Health Shield', '2026-10-05', '2027-01-05', 'Active'),  -- expires in 15 days
(102, 'POL-MOTR-100234', 1, 2, 'Motor Secure',  '2026-11-12', '2027-11-11', 'Active'),  -- cust 1 has 2 active
(103, 'POL-LIFE-100345', 2, 1, 'Term Life',     '2026-10-18', '2027-10-17', 'Active'),
(104, 'POL-HLTH-100456', 2, 3, 'Health Shield', '2026-01-10', '2027-01-09', 'Active'),  -- expires in 19 days; cust 2 has 2 active
(105, 'POL-HOME-100567', 3, 4, 'Home Protect',  '2026-11-20', '2027-11-19', 'Active'),
(106, 'POL-LIFE-100678', 3, 3, 'Term Life',     '2026-12-01', '2027-11-30', 'Active'),  -- cust 3 has 2 active
(107, 'POL-HLTH-100789', 4, 5, 'Health Shield', '2026-01-18', '2027-01-17', 'Active'),  -- expires in 27 days
(108, 'POL-MOTR-100890', 5, 2, 'Motor Secure',  '2026-12-08', '2027-12-07', 'Active'),
(109, 'POL-LIFE-100901', 6, 6, 'Term Life',     '2026-10-25', '2027-10-24', 'Active'),
(110, 'POL-MOTR-100999', 7, 5, 'Motor Secure',  '2025-11-01', '2026-10-31', 'Expired'); -- inactive

INSERT INTO dbo.premiums VALUES
(1,  101, '2026-10-05', 18000.00),
(2,  102, '2026-11-12', 12000.00),
(3,  103, '2026-10-18', 32000.00),
(4,  104, '2026-01-10', 24000.00),
(5,  105, '2026-11-20', 15000.00),
(6,  106, '2026-12-01', 40000.00),
(7,  107, '2026-01-18', 36000.00),
(8,  108, '2026-12-08', 14000.00),
(9,  109, '2026-10-25', 16000.00),
(10, 110, '2025-11-01', 10000.00);

-- Claims only on policies 101, 102, 104, 105, 107 (policies 103, 106, 108, 109, 110 have NO claims)
INSERT INTO dbo.claims VALUES
(501, 101, '2026-11-15', 15000.00, 12000.00, 'Settled'),
(502, 102, '2026-12-01',  9000.00,  7500.00, 'Settled'),
(503, 104, '2026-08-19', 22000.00, 18000.00, 'Settled'),
(504, 105, '2026-12-10',  8000.00,  6000.00, 'Approved'),
(505, 107, '2026-09-25', 30000.00, 24000.00, 'Settled');
GO

-- ============================================================================
-- TASK 1: EIGHT MANAGEMENT QUERIES (Reference Report Date = 2026-12-21)
-- ============================================================================
DECLARE @ReportDate DATE = '2026-12-21';

-- Q1. Policies expiring in the next 30 days
SELECT
    p.policy_number,
    c.full_name                                AS customer_name,
    p.product_name,
    p.end_date,
    DATEDIFF(DAY, @ReportDate, p.end_date)     AS days_to_expiry
FROM dbo.policies p
INNER JOIN dbo.customers c ON p.customer_id = c.customer_id
WHERE p.status = 'Active'
  AND p.end_date BETWEEN @ReportDate AND DATEADD(DAY, 30, @ReportDate)
ORDER BY p.end_date ASC;

-- Q2. Premium collected per product
SELECT
    p.product_name,
    COUNT(DISTINCT p.policy_id)                AS policy_count,
    SUM(pr.amount_paid)                        AS total_premium_collected
FROM dbo.policies p
INNER JOIN dbo.premiums pr ON p.policy_id = pr.policy_id
GROUP BY p.product_name
ORDER BY total_premium_collected DESC;

-- Q3. Customers with more than one active policy (WHERE vs HAVING)
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(p.policy_id)                         AS active_policy_count
FROM dbo.customers c
INNER JOIN dbo.policies p ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(p.policy_id) > 1
ORDER BY active_policy_count DESC, c.customer_id ASC;

-- Q4. Claim ratio per product (Approved Claims / Total Premium Collected %)
WITH ProductPrem AS (
    SELECT p.product_name, SUM(pr.amount_paid) AS total_premium
    FROM dbo.policies p
    INNER JOIN dbo.premiums pr ON p.policy_id = pr.policy_id
    GROUP BY p.product_name
),
ProductClaim AS (
    SELECT p.product_name, SUM(cl.approved_amount) AS total_claims_approved
    FROM dbo.policies p
    INNER JOIN dbo.claims cl ON p.policy_id = cl.policy_id
    GROUP BY p.product_name
)
SELECT
    pp.product_name,
    pp.total_premium,
    ISNULL(pc.total_claims_approved, 0.00)     AS total_claims_approved,
    ROUND(100.0 * ISNULL(pc.total_claims_approved, 0.00) / NULLIF(pp.total_premium, 0), 2) AS claim_ratio_pct
FROM ProductPrem pp
LEFT JOIN ProductClaim pc ON pp.product_name = pc.product_name
ORDER BY claim_ratio_pct DESC;

-- Q5. Policies without claims
SELECT
    p.policy_number,
    c.full_name                                AS customer_name,
    p.product_name,
    p.status
FROM dbo.policies p
INNER JOIN dbo.customers c ON p.customer_id = c.customer_id
LEFT  JOIN dbo.claims cl   ON p.policy_id   = cl.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

-- Q6. Average premium by customer age band
SELECT
    CASE
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 18 AND 30 THEN '18-30'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 31 AND 45 THEN '31-45'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END                                        AS age_band,
    COUNT(pr.premium_id)                       AS policy_count,
    ROUND(AVG(pr.amount_paid), 2)              AS avg_premium
FROM dbo.customers c
INNER JOIN dbo.policies p  ON c.customer_id = p.customer_id
INNER JOIN dbo.premiums pr ON p.policy_id   = pr.policy_id
GROUP BY CASE
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 18 AND 30 THEN '18-30'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 31 AND 45 THEN '31-45'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @ReportDate) BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END
ORDER BY age_band;

-- Q7. Monthly new policies
SELECT
    FORMAT(p.start_date, 'yyyy-MM')            AS policy_month,
    COUNT(p.policy_id)                         AS new_policies,
    SUM(pr.amount_paid)                        AS initial_premium
FROM dbo.policies p
INNER JOIN dbo.premiums pr ON p.policy_id = pr.policy_id
GROUP BY FORMAT(p.start_date, 'yyyy-MM')
ORDER BY policy_month ASC;

-- Q8. Top-5 agents by premium collected
SELECT TOP 5
    a.agent_code,
    a.agent_name,
    a.region,
    COUNT(p.policy_id)                         AS policies_sold,
    SUM(pr.amount_paid)                        AS total_premium
FROM dbo.agents a
INNER JOIN dbo.policies p  ON a.agent_id  = p.agent_id
INNER JOIN dbo.premiums pr ON p.policy_id = pr.policy_id
GROUP BY a.agent_code, a.agent_name, a.region
ORDER BY total_premium DESC, a.agent_code ASC;
GO

-- ============================================================================
-- TASK 2: DATEADD, DATEDIFF, CASE & STRING FUNCTIONS (Age Bands + Masked Policy #)
-- ============================================================================
DECLARE @AsOf DATE = '2026-12-21';

SELECT
    p.policy_id,
    CONCAT(
        LEFT(UPPER(p.policy_number), 4),
        REPLICATE('*', LEN(p.policy_number) - 8),
        RIGHT(p.policy_number, 4)
    )                                          AS masked_policy_number,
    UPPER(c.full_name)                         AS customer_name,
    DATEDIFF(YEAR, c.date_of_birth, @AsOf)     AS age_years,
    CASE
        WHEN DATEDIFF(YEAR, c.date_of_birth, @AsOf) <= 30 THEN '18-30 (Young Adult)'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @AsOf) <= 45 THEN '31-45 (Mid-Career)'
        WHEN DATEDIFF(YEAR, c.date_of_birth, @AsOf) <= 60 THEN '46-60 (Pre-Retire)'
        ELSE '60+ (Senior)'
    END                                        AS policy_age_band,
    DATEADD(DAY, -30, p.end_date)              AS renewal_reminder_date,
    CASE
        WHEN p.status <> 'Active' THEN 'Inactive'
        WHEN p.end_date <= DATEADD(DAY, 30, @AsOf) THEN 'Renewal Due Soon'
        ELSE 'In Force'
    END                                        AS renewal_status
FROM dbo.policies p
INNER JOIN dbo.customers c ON p.customer_id = c.customer_id
ORDER BY p.policy_id;
GO
