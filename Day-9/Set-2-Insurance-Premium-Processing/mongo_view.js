// Run in mongosh. Assumed collection: customerCommunications
// Example fields: customerId, type, complaintStatus, message, createdAt
db.createView(
  "unresolved_customer_complaints",
  "customerCommunications",
  [
    {
      $match: {
        type: "Complaint",
        complaintStatus: { $in: ["Open", "Unresolved", "Pending"] }
      }
    },
    {
      $project: {
        _id: 1,
        customerId: 1,
        message: 1,
        complaintStatus: 1,
        createdAt: 1
      }
    }
  ]
);

// Query the view:
db.unresolved_customer_complaints.find();
