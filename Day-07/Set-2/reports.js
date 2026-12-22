// Day 7 - Set 2: Bank Loan Portfolio
// MongoDB collections: loans, customers, repayments
// Assumed references: loans.customerId; repayments.loanId.

const loansWithCustomers = [
  { $lookup: {
      from: "customers",
      localField: "customerId",
      foreignField: "_id",
      as: "customer"
  }},
  { $unwind: { path: "$customer", preserveNullAndEmptyArrays: true } },
  { $project: { loanNumber: 1, principalAmount: 1, outstandingAmount: 1,
                customerName: "$customer.customerName" } }
];

const loansWithRepayments = [
  { $lookup: {
      from: "repayments",
      localField: "_id",
      foreignField: "loanId",
      as: "repayments"
  }},
  { $project: { loanNumber: 1, outstandingAmount: 1,
                repayments: 1, repaymentCount: { $size: "$repayments" } } }
];

const lastRepaymentPerLoan = [
  { $lookup: {
      from: "repayments",
      let: { currentLoanId: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loanId", "$$currentLoanId"] } } },
        { $sort: { repaymentDate: -1 } },
        { $limit: 1 }
      ],
      as: "lastRepayment"
  }},
  { $unwind: { path: "$lastRepayment", preserveNullAndEmptyArrays: true } },
  { $project: { loanNumber: 1, outstandingAmount: 1,
                lastRepaymentDate: "$lastRepayment.repaymentDate",
                lastRepaymentAmount: "$lastRepayment.amount" } }
];

// Example execution:
// db.loans.aggregate(loansWithCustomers)
// db.loans.aggregate(loansWithRepayments)
// db.loans.aggregate(lastRepaymentPerLoan)
