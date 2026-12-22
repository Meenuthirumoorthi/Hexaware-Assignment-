/*
DAY 7 - SET 2: BANK LOAN PORTFOLIO
SQL SERVER 2025

Assumed tables:
Customers(CustomerID, CustomerName)
Branches(BranchID, BranchName, Region)
Loans(LoanID, CustomerID, BranchID, PrincipalAmount,
      OutstandingAmount, LoanDate, InstalmentsDue,
      InstalmentsPaid, Status)
Repayments(RepaymentID, LoanID, RepaymentDate, Amount)
Guarantors(GuarantorID, LoanID, CustomerID)
*/

-- 1. Loans overdue by more than three instalments.
SELECT
    l.LoanID,
    c.CustomerName,
    l.InstalmentsDue,
    l.InstalmentsPaid,
    l.InstalmentsDue - l.InstalmentsPaid AS UnpaidInstalments
FROM Loans l
INNER JOIN Customers c
    ON l.CustomerID = c.CustomerID
WHERE l.InstalmentsDue - l.InstalmentsPaid > 3;


-- 2. Customers with loans in more than one branch.
SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(DISTINCT l.BranchID) AS BranchCount
FROM Customers c
INNER JOIN Loans l
    ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;


-- 3. Guarantors who are also borrowers.
SELECT DISTINCT
    c.CustomerID,
    c.CustomerName,
    g.LoanID AS GuaranteedLoanID
FROM Guarantors g
INNER JOIN Customers c
    ON g.CustomerID = c.CustomerID
INNER JOIN Loans l
    ON g.CustomerID = l.CustomerID;


-- 4. Branches with no loans.
SELECT
    b.BranchID,
    b.BranchName
FROM Branches b
LEFT JOIN Loans l
    ON b.BranchID = l.BranchID
WHERE l.LoanID IS NULL;


-- 5. Customers whose total loan exposure exceeds
-- the average customer exposure in their branch.
WITH CustomerExposure AS (
    SELECT
        CustomerID,
        BranchID,
        SUM(OutstandingAmount) AS TotalExposure
    FROM Loans
    GROUP BY CustomerID, BranchID
)
SELECT
    c.CustomerID,
    c.CustomerName,
    ce.BranchID,
    ce.TotalExposure
FROM CustomerExposure ce
INNER JOIN Customers c
    ON ce.CustomerID = c.CustomerID
WHERE ce.TotalExposure > (
    SELECT AVG(CAST(ce2.TotalExposure AS DECIMAL(18,2)))
    FROM CustomerExposure ce2
    WHERE ce2.BranchID = ce.BranchID
);


-- 6. Customers with loans but no repayment in the last 60 days.
SELECT DISTINCT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    INNER JOIN Repayments r
        ON l.LoanID = r.LoanID
    WHERE l.CustomerID = c.CustomerID
      AND r.RepaymentDate >= DATEADD(DAY, -60, GETDATE())
);


-- 7. Branches whose highest loan is greater than
-- the bank-wide average of branch maximum loan amounts.
WITH BranchMaximum AS (
    SELECT
        BranchID,
        MAX(PrincipalAmount) AS HighestLoan
    FROM Loans
    GROUP BY BranchID
)
SELECT
    b.BranchID,
    b.BranchName,
    bm.HighestLoan
FROM BranchMaximum bm
INNER JOIN Branches b
    ON bm.BranchID = b.BranchID
WHERE bm.HighestLoan > (
    SELECT AVG(CAST(HighestLoan AS DECIMAL(18,2)))
    FROM BranchMaximum
);


-- 8. Total outstanding loan amount per branch.
SELECT
    b.BranchID,
    b.BranchName,
    COALESCE(SUM(l.OutstandingAmount), 0) AS TotalOutstanding
FROM Branches b
LEFT JOIN Loans l
    ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName;


-- 9. Loans without any repayment records using NOT EXISTS.
SELECT
    l.LoanID,
    l.CustomerID,
    l.OutstandingAmount
FROM Loans l
WHERE NOT EXISTS (
    SELECT 1
    FROM Repayments r
    WHERE r.LoanID = l.LoanID
);


-- 10. Customers whose loan exposure is greater than
-- at least one other customer's exposure in the same branch.
WITH CustomerExposure AS (
    SELECT
        CustomerID,
        BranchID,
        SUM(OutstandingAmount) AS TotalExposure
    FROM Loans
    GROUP BY CustomerID, BranchID
)
SELECT
    c.CustomerID,
    c.CustomerName,
    ce.BranchID,
    ce.TotalExposure
FROM CustomerExposure ce
INNER JOIN Customers c
    ON ce.CustomerID = c.CustomerID
WHERE ce.TotalExposure > ANY (
    SELECT ce2.TotalExposure
    FROM CustomerExposure ce2
    WHERE ce2.BranchID = ce.BranchID
      AND ce2.CustomerID <> ce.CustomerID
);

-- NESTED SUBQUERY:

SELECT
    BranchID,
    BranchName
FROM Branches
WHERE BranchID IN (
    SELECT BranchID
    FROM Loans
    GROUP BY BranchID
    HAVING MAX(PrincipalAmount) > (
        SELECT AVG(CAST(HighestLoan AS DECIMAL(18,2)))
        FROM (
            SELECT MAX(PrincipalAmount) AS HighestLoan
            FROM Loans
            GROUP BY BranchID
        ) AS BranchTotals
    )
);
