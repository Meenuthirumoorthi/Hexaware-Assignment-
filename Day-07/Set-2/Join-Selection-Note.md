# Bank Loan Portfolio

# Join and Subquery Selection Note – Bank Loan Portfolio

## Join choices
- INNER JOIN: use when a matching customer, loan, branch, or repayment is required.
- LEFT JOIN: use to retain every branch, including branches with no loans.
- Self-related customer check: the guarantor's CustomerID is matched to Customers and Loans to identify guarantors who also have borrower records.
- $lookup in MongoDB: joins loan documents to customer and repayment collections.

## Subquery choices
- Correlated subquery: the branch ID from the outer loan result is referenced to calculate the average customer exposure within that branch.
- EXISTS: confirms that a customer has at least one loan.
- NOT EXISTS: excludes customers with a repayment in the last 60 days.
- Nested subquery: calculates each branch's maximum loan, then compares it with the average of those branch maximums.
- ANY: checks whether exposure exceeds at least one other customer exposure in the same branch.

## MongoDB last repayment
The last-repayment pipeline uses a pipeline-form $lookup, sorts repayments newest first, and limits the result to one document per loan. Ensure repaymentDate is stored as a BSON Date and loanId is indexed.
