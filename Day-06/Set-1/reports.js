// ============================================================================
// Day 6 - Set 1: Retail Sales Reporting (MongoDB 8.0 mongosh script)
// File: reports.js
// Purpose: Three aggregation pipelines using $match, $group, and $sort
//   1. Month-wise sales
//   2. Top-5 products by revenue
//   3. Average basket value per city
// ============================================================================

use("day6_retail_sales_db");

db.retail_orders.drop();

// Seed denormalised order documents matching SQL Server Set 1 dataset
db.retail_orders.insertMany([
  { order_id: 1001, city: "Bengaluru", status: "Completed", order_date: new Date("2026-10-05T10:00:00Z"), items: [{ product_id: 101, product_name: "Wireless Earbuds Pro", qty: 2, unit_price: 3500 }, { product_id: 104, product_name: "Arabica Coffee Beans 1kg", qty: 2, unit_price: 950 }] },
  { order_id: 1002, city: "Bengaluru", status: "Completed", order_date: new Date("2026-10-18T11:00:00Z"), items: [{ product_id: 102, product_name: "USB-C Fast Charger 65W", qty: 1, unit_price: 1800 }] },
  { order_id: 1003, city: "Bengaluru", status: "Completed", order_date: new Date("2026-11-12T12:00:00Z"), items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 1, unit_price: 4500 }] },
  { order_id: 1004, city: "Bengaluru", status: "Pending",   order_date: new Date("2026-12-03T13:00:00Z"), items: [{ product_id: 108, product_name: "Stainless Water Bottle", qty: 2, unit_price: 850 }] },
  { order_id: 1005, city: "Mumbai",    status: "Completed", order_date: new Date("2026-10-09T14:00:00Z"), items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 2, unit_price: 4500 }] },
  { order_id: 1006, city: "Mumbai",    status: "Completed", order_date: new Date("2026-11-04T15:00:00Z"), items: [{ product_id: 107, product_name: "Running Sneakers", qty: 1, unit_price: 3200 }] },
  { order_id: 1007, city: "Mumbai",    status: "Completed", order_date: new Date("2026-11-22T16:00:00Z"), items: [{ product_id: 101, product_name: "Wireless Earbuds Pro", qty: 1, unit_price: 3500 }, { product_id: 105, product_name: "Cold-Pressed Olive Oil", qty: 2, unit_price: 1200 }] },
  { order_id: 1008, city: "Mumbai",    status: "Completed", order_date: new Date("2026-12-10T17:00:00Z"), items: [{ product_id: 107, product_name: "Running Sneakers", qty: 2, unit_price: 3200 }] },
  { order_id: 1009, city: "Bengaluru", status: "Completed", order_date: new Date("2026-11-22T18:00:00Z"), items: [{ product_id: 101, product_name: "Wireless Earbuds Pro", qty: 2, unit_price: 3500 }, { product_id: 106, product_name: "Cotton Crew T-Shirt", qty: 3, unit_price: 700 }] },
  { order_id: 1010, city: "Delhi",     status: "Pending",   order_date: new Date("2026-11-22T19:00:00Z"), items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 2, unit_price: 4500 }] },
  { order_id: 1011, city: "Mumbai",    status: "Completed", order_date: new Date("2026-12-08T10:30:00Z"), items: [{ product_id: 102, product_name: "USB-C Fast Charger 65W", qty: 2, unit_price: 1800 }, { product_id: 104, product_name: "Arabica Coffee Beans 1kg", qty: 3, unit_price: 950 }] },
  { order_id: 1012, city: "Hyderabad", status: "Completed", order_date: new Date("2026-12-14T11:30:00Z"), items: [{ product_id: 105, product_name: "Cold-Pressed Olive Oil", qty: 2, unit_price: 1200 }, { product_id: 108, product_name: "Stainless Water Bottle", qty: 1, unit_price: 850 }] }
]);

// Pipeline 1: Month-wise Sales (across all active/placed orders)
print("\n=== Pipeline 1: Month-wise Sales ===");
printjson(db.retail_orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  { $unwind: "$items" },
  {
    $group: {
      _id: { $dateToString: { format: "%Y-%m", date: "$order_date" } },
      order_ids: { $addToSet: "$order_id" },
      total_units: { $sum: "$items.qty" },
      monthly_revenue: { $sum: { $multiply: ["$items.qty", "$items.unit_price"] } }
    }
  },
  {
    $project: {
      _id: 0,
      sales_month: "$_id",
      total_orders: { $size: "$order_ids" },
      total_units: 1,
      monthly_revenue: 1
    }
  },
  { $sort: { sales_month: 1 } }
]).toArray());

// Pipeline 2: Top-5 Products by Revenue
print("\n=== Pipeline 2: Top-5 Products by Revenue ===");
printjson(db.retail_orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  { $unwind: "$items" },
  {
    $group: {
      _id: { product_id: "$items.product_id", product_name: "$items.product_name" },
      units_sold: { $sum: "$items.qty" },
      total_revenue: { $sum: { $multiply: ["$items.qty", "$items.unit_price"] } }
    }
  },
  {
    $project: {
      _id: 0,
      product_id: "$_id.product_id",
      product_name: "$_id.product_name",
      units_sold: 1,
      total_revenue: 1
    }
  },
  { $sort: { total_revenue: -1, product_id: 1 } },
  { $limit: 5 }
]).toArray());

// Pipeline 3: Average Basket Value per City
print("\n=== Pipeline 3: Average Basket Value per City ===");
printjson(db.retail_orders.aggregate([
  { $match: { status: { $in: ["Completed", "Pending"] } } },
  {
    $addFields: {
      order_total: {
        $sum: {
          $map: {
            input: "$items",
            as: "it",
            in: { $multiply: ["$$it.qty", "$$it.unit_price"] }
          }
        }
      }
    }
  },
  {
    $group: {
      _id: "$city",
      order_count: { $sum: 1 },
      avg_basket_value: { $avg: "$order_total" }
    }
  },
  {
    $project: {
      _id: 0,
      city: "$_id",
      order_count: 1,
      avg_basket_value: { $round: ["$avg_basket_value", 2] }
    }
  },
  { $sort: { avg_basket_value: -1 } }
]).toArray());
