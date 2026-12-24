// Run in mongosh. Assumed collection: notificationLog
// Example fields: subscriberId, message, isRead, createdAt
db.createView(
  "unread_notification_count_by_subscriber",
  "notificationLog",
  [
    { $match: { isRead: false } },
    {
      $group: {
        _id: "$subscriberId",
        unreadCount: { $sum: 1 }
      }
    },
    {
      $project: {
        _id: 0,
        subscriberId: "$_id",
        unreadCount: 1
      }
    },
    { $sort: { subscriberId: 1 } }
  ]
);

// Query the view:
db.unread_notification_count_by_subscriber.find();
