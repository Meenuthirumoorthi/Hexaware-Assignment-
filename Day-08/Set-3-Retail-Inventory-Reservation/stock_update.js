// DELIVERABLE: stock_update.js
// Single-document atomic stock reservation.
// Assumes RetailDB.products: { product_id: 25, stock: 10 }
const result = db.products.updateOne(
  { product_id: 25, stock: { $gte: 3 } },
  { $inc: { stock: -3 } }
);

if (result.matchedCount === 1 && result.modifiedCount === 1) {
  print("Stock reserved successfully");
} else {
  print("Product missing or insufficient stock");
}

// $inc changes the stock value atomically within this one document.
