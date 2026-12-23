/*
DELIVERABLE: statement_cte.sql
Assumed table:
Transactions(Transaction_ID, Account_ID, Transaction_Date, Amount, Balance)
*/
DECLARE @MonthStart DATE = '2026-12-01';
DECLARE @NextMonth DATE = DATEADD(MONTH, 1, @MonthStart);

WITH MonthlyStatement AS
(
    SELECT Transaction_ID, Account_ID, Transaction_Date, Amount, Balance
    FROM dbo.Transactions
    WHERE Transaction_Date >= @MonthStart
      AND Transaction_Date < @NextMonth
)
SELECT
    Transaction_ID,
    Account_ID,
    Transaction_Date,
    Amount,
    Balance,
    ROW_NUMBER() OVER
      (PARTITION BY Account_ID ORDER BY Transaction_Date, Transaction_ID) AS Row_No,
    LAG(Balance) OVER
      (PARTITION BY Account_ID ORDER BY Transaction_Date, Transaction_ID) AS Previous_Balance
FROM MonthlyStatement
ORDER BY Account_ID, Transaction_Date, Transaction_ID;
