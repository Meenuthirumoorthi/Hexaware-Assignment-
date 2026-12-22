/*
Day 7 - Set 2: Bank Loan Portfolio
SQL Server 2025
Assumed tables:
Customers(CustomerID, CustomerName)
Branches(BranchID, BranchName, Region)
Loans(LoanID, CustomerID, BranchID, PrincipalAmount, OutstandingAmount,
      LoanDate, InstalmentDueDate, InstalmentsDue, InstalmentsPaid, Status)
Repayments(RepaymentID, LoanID, RepaymentDate, Amount)
Guarantors(GuarantorID, LoanID, CustomerID)
*/
-- 1. Loans overdue by more than three instalments.
SELECT l.LoanID, c.CustomerName, l.InstalmentsDue, l.InstalmentsPaid,
       l.InstalmentsDue - l.InstalmentsPaid AS UnpaidInstalments
FROM Loans l JOIN Customers c ON c.CustomerID = l.CustomerID
WHERE l.InstalmentsDue - l.InstalmentsPaid > 3;

-- 2. Customers with loans in more than one branch.
SELECT c.CustomerID, c.CustomerName, COUNT(DISTINCT l.BranchID) AS BranchCount
FROM Customers c JOIN Loans l ON l.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;

-- 3. Guarantors who are also borrowers (self-related customer match).
SELECT DISTINCT g.CustomerID, c.CustomerName, g.LoanID AS GuaranteedLoanID
FROM Guarantors g
JOIN Customers c ON c.CustomerID = g.CustomerID
JOIN Loans borrowerLoan ON borrowerLoan.CustomerID = g.CustomerID;

-- 4. Branches with no loans (LEFT JOIN).
SELECT b.BranchID, b.BranchName
FROM Branches b LEFT JOIN Loans l ON l.BranchID = b.BranchID
WHERE l.LoanID IS NULL;

-- 5. Customers whose total loan exposure exceeds their branch average (correlated subquery).
SELECT c.CustomerID, c.CustomerName, l.BranchID,
       SUM(l.OutstandingAmount) AS TotalExposure
FROM Customers c JOIN Loans l ON l.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName, l.BranchID
HAVING SUM(l.OutstandingAmount) >
       (SELECT AVG(x.CustomerExposure)
        FROM (SELECT SUM(l2.OutstandingAmount) AS CustomerExposure
              FROM Loans l2
              WHERE l2.BranchID = l.BranchID
              GROUP BY l2.CustomerID) x);

-- 6. Customers with a loan but no repayment in the last 60 days (EXISTS / NOT EXISTS).
SELECT DISTINCT c.CustomerID, c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Loans l WHERE l.CustomerID = c.CustomerID)
  AND NOT EXISTS (
      SELECT 1 FROM Loans l
      JOIN Repayments r ON r.LoanID = l.LoanID
      WHERE l.CustomerID = c.CustomerID
        AND r.RepaymentDate >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE))
  );

-- 7. Branches whose highest loan is greater than the bank-wide average of branch maximums.
SELECT b.BranchID, b.BranchName, MAX(l.PrincipalAmount) AS HighestLoan
FROM Branches b JOIN Loans l ON l.BranchID = b.BranchID
GROUP BY b.BranchID, b.BranchName
HAVING MAX(l.PrincipalAmount) >
       (SELECT AVG(BranchMaximum)
        FROM (SELECT MAX(PrincipalAmount) AS BranchMaximum
              FROM Loans GROUP BY BranchID) maxima);

-- 8. Total outstanding exposure by branch.
SELECT b.BranchName, SUM(l.OutstandingAmount) AS TotalOutstanding
FROM Branches b LEFT JOIN Loans l ON l.BranchID = b.BranchID
GROUP BY b.BranchName;

-- 9. Loans with no repayment record (NOT EXISTS).
SELECT l.LoanID, l.CustomerID, l.OutstandingAmount
FROM Loans l
WHERE NOT EXISTS (SELECT 1 FROM Repayments r WHERE r.LoanID = l.LoanID);

-- 10. Customers whose loan exposure is greater than at least one customer exposure in the same branch (ANY).
SELECT c.CustomerID, c.CustomerName, l.BranchID,
       SUM(l.OutstandingAmount) AS Exposure
FROM Customers c JOIN Loans l ON l.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName, l.BranchID
HAVING SUM(l.OutstandingAmount) > ANY (
    SELECT SUM(l2.OutstandingAmount)
    FROM Loans l2
    WHERE l2.BranchID = l.BranchID
    GROUP BY l2.CustomerID
);
