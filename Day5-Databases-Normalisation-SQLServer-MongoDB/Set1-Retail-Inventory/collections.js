// Day 5 - Set 1: Retail Inventory and Product Reviews
// Run with mongosh. This script recreates the dedicated sample collection.
// WARNING: It drops the existing "reviews" collection in RetailReviewDB.

const retailDB = db.getSiblingDB("RetailReviewDB");

// Recreate the collection so the script can be run consistently.
if (retailDB.getCollectionNames().includes("reviews")) {
    retailDB.reviews.drop();
}

retailDB.createCollection("reviews", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: ["review_id", "sku", "rating", "review_text", "created_at"],
            properties: {
                review_id: { bsonType: "int", description: "Required integer review ID" },
                sku: { bsonType: "string" },
                rating: { bsonType: "int", minimum: 1, maximum: 5 },
                review_text: { bsonType: "string", minLength: 1 },
                customer_id: { bsonType: "string" },
                created_at: { bsonType: "date" },
                tags: { bsonType: "array", items: { bsonType: "string" } }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});

// Insert 10 review documents
retailDB.reviews.insertMany([
    { review_id: NumberInt(1), sku: "P101", rating: NumberInt(5), review_text: "Excellent laptop performance", customer_id: "C101", created_at: new Date("2026-12-01"), tags: ["laptop", "performance"] },
    { review_id: NumberInt(2), sku: "P102", rating: NumberInt(4), review_text: "Good wireless mouse", customer_id: "C102", created_at: new Date("2026-12-02"), tags: ["mouse", "wireless"] },
    { review_id: NumberInt(3), sku: "P103", rating: NumberInt(5), review_text: "Comfortable keyboard", customer_id: "C103", created_at: new Date("2026-12-03"), tags: ["keyboard"] },
    { review_id: NumberInt(4), sku: "P104", rating: NumberInt(3), review_text: "Chair quality is average", customer_id: "C104", created_at: new Date("2026-12-04"), tags: ["chair", "furniture"] },
    { review_id: NumberInt(5), sku: "P105", rating: NumberInt(4), review_text: "Useful notebook", customer_id: "C105", created_at: new Date("2026-12-05"), tags: ["stationery"] },
    { review_id: NumberInt(6), sku: "P106", rating: NumberInt(5), review_text: "Excellent refrigerator", customer_id: "C106", created_at: new Date("2026-12-06"), tags: ["appliance"] },
    { review_id: NumberInt(7), sku: "P107", rating: NumberInt(4), review_text: "Comfortable shoes", customer_id: "C107", created_at: new Date("2026-12-07"), tags: ["shoes", "sports"] },
    { review_id: NumberInt(8), sku: "P108", rating: NumberInt(5), review_text: "Very helpful programming book", customer_id: "C108", created_at: new Date("2026-12-08"), tags: ["book", "programming"] },
    { review_id: NumberInt(9), sku: "P101", rating: NumberInt(4), review_text: "Battery life is good", customer_id: "C109", created_at: new Date("2026-12-09"), tags: ["laptop", "battery"] },
    { review_id: NumberInt(10), sku: "P102", rating: NumberInt(2), review_text: "Mouse connection is unstable", customer_id: "C110", created_at: new Date("2026-12-10"), tags: ["mouse", "connection"] }
]);

print("Inserted review documents:");
retailDB.reviews.find().forEach(printjson);

// updateOne demonstration
retailDB.reviews.updateOne(
    { review_id: NumberInt(2) },
    { $set: { rating: NumberInt(5), review_text: "Excellent wireless mouse" } }
);

print("Updated review 2:");
printjson(retailDB.reviews.findOne({ review_id: NumberInt(2) }));

// deleteOne demonstration
retailDB.reviews.deleteOne({ review_id: NumberInt(10) });

print("Remaining reviews after deleting review 10:");
retailDB.reviews.find().sort({ review_id: 1 }).forEach(printjson);
print("Remaining review count: " + retailDB.reviews.countDocuments());
