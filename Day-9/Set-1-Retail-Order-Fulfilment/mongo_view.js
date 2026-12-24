// Run in mongosh. Assumed collection: orders
// Example document fields: customerId, status, totalAmount, orderDate
db.createView(
  "order_status_counts",
  "orders",
  [
    {
      $group: {
        _id: "$status",
        orderCount: { $sum: 1 },
        totalOrderValue: { $sum: "$totalAmount" }
      }
    },
    { $project: { _id: 0, status: "$_id", orderCount: 1, totalOrderValue: 1 } },
    { $sort: { status: 1 } }
  ]
);

// Query the view:
db.order_status_counts.find();
