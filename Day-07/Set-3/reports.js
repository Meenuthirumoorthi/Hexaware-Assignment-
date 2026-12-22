// Day 7 - Set 3: Retail Returns and Refunds
// MongoDB collections: returns, returnsFeedback, products, customers
// Assumed references: returns.productId/customerId; returnsFeedback.returnId.

const returnsWithFeedback = [
  { $lookup: {
      from: "returnsFeedback",
      localField: "_id",
      foreignField: "returnId",
      as: "feedback"
  }},
  { $project: { returnNumber: 1, productId: 1, customerId: 1,
                returnReason: 1, feedback: 1 } }
];

const returnsWithProductAndCustomer = [
  { $lookup: {
      from: "products",
      localField: "productId",
      foreignField: "_id",
      as: "product"
  }},
  { $lookup: {
      from: "customers",
      localField: "customerId",
      foreignField: "_id",
      as: "customer"
  }},
  { $unwind: { path: "$product", preserveNullAndEmptyArrays: true } },
  { $unwind: { path: "$customer", preserveNullAndEmptyArrays: true } },
  { $project: { returnNumber: 1, returnDate: 1,
                productName: "$product.productName",
                customerName: "$customer.customerName",
                returnReason: 1 } }
];

const feedbackSummaryByReturn = [
  { $lookup: {
      from: "returnsFeedback",
      let: { rid: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$returnId", "$$rid"] } } },
        { $group: {
            _id: "$sentiment",
            feedbackCount: { $sum: 1 },
            averageRating: { $avg: "$rating" }
        }}
      ],
      as: "feedbackSummary"
  }},
  { $project: { returnNumber: 1, productId: 1, feedbackSummary: 1 } }
];

// Example execution:
// db.returns.aggregate(returnsWithFeedback)
// db.returns.aggregate(returnsWithProductAndCustomer)
// db.returns.aggregate(feedbackSummaryByReturn)
