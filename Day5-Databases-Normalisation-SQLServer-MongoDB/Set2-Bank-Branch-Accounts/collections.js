// Day 5 - Set 2: Bank Branch Customer Activity Logs
// Run in mongosh. Uses a capped collection and inserts 20 login events.

const bankDB = db.getSiblingDB("BankActivityDB");

// Recreate only this assignment's sample collection.
// WARNING: Existing activityLogs collection in BankActivityDB will be dropped.
if (bankDB.getCollectionNames().includes("activityLogs")) {
    bankDB.activityLogs.drop();
}

bankDB.createCollection("activityLogs", {
    capped: true,
    size: 1048576, // 1 MB
    max: 1000
});

// Insert 20 sample activity documents.
const events = [
    { customerId: "CUST001", eventType: "login", device: "Android", city: "Coimbatore", eventTime: ISODate("2026-12-01T08:10:00Z") },
    { customerId: "CUST002", eventType: "login", device: "Web", city: "Chennai", eventTime: ISODate("2026-12-01T08:20:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Web", city: "Coimbatore", eventTime: ISODate("2026-12-02T09:00:00Z") },
    { customerId: "CUST003", eventType: "login", device: "iOS", city: "Salem", eventTime: ISODate("2026-12-02T09:30:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Android", city: "Coimbatore", eventTime: ISODate("2026-12-03T07:45:00Z") },
    { customerId: "CUST004", eventType: "login", device: "Web", city: "Madurai", eventTime: ISODate("2026-12-03T10:15:00Z") },
    { customerId: "CUST005", eventType: "login", device: "Android", city: "Erode", eventTime: ISODate("2026-12-04T11:00:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Web", city: "Coimbatore", eventTime: ISODate("2026-12-05T08:05:00Z") },
    { customerId: "CUST006", eventType: "login", device: "iOS", city: "Trichy", eventTime: ISODate("2026-12-05T12:30:00Z") },
    { customerId: "CUST007", eventType: "login", device: "Web", city: "Bengaluru", eventTime: ISODate("2026-12-06T13:00:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Android", city: "Coimbatore", eventTime: ISODate("2026-12-07T06:50:00Z") },
    { customerId: "CUST008", eventType: "login", device: "Web", city: "Hyderabad", eventTime: ISODate("2026-12-07T14:20:00Z") },
    { customerId: "CUST009", eventType: "login", device: "Android", city: "Mumbai", eventTime: ISODate("2026-12-08T15:10:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Web", city: "Coimbatore", eventTime: ISODate("2026-12-09T08:40:00Z") },
    { customerId: "CUST010", eventType: "login", device: "iOS", city: "Pune", eventTime: ISODate("2026-12-09T16:00:00Z") },
    { customerId: "CUST002", eventType: "login", device: "Android", city: "Chennai", eventTime: ISODate("2026-12-10T07:15:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Android", city: "Coimbatore", eventTime: ISODate("2026-12-11T09:25:00Z") },
    { customerId: "CUST003", eventType: "login", device: "Web", city: "Salem", eventTime: ISODate("2026-12-11T17:35:00Z") },
    { customerId: "CUST004", eventType: "login", device: "Android", city: "Madurai", eventTime: ISODate("2026-12-12T08:55:00Z") },
    { customerId: "CUST001", eventType: "login", device: "Web", city: "Coimbatore", eventTime: ISODate("2026-12-13T10:05:00Z") }
];

bankDB.activityLogs.insertMany(events);

print("Inserted activity log count: " + bankDB.activityLogs.countDocuments());

print("Latest five login events for CUST001:");
bankDB.activityLogs.find({
    customerId: "CUST001",
    eventType: "login"
}).sort({
    eventTime: -1
}).limit(5).forEach(printjson);
