// Day 7 - Set 1: Logistics Shipment Analysis
// MongoDB collections: shipments, deliveryEvents, customers, carriers
// Assumed reference fields: shipments.customerId/carrierId; deliveryEvents.shipmentId.

const shipmentsWithEvents = [
  { $lookup: {
      from: "deliveryEvents",
      localField: "_id",
      foreignField: "shipmentId",
      as: "deliveryEvents"
  }},
  { $project: { shipmentNumber: 1, customerId: 1, carrierId: 1,
                deliveryEvents: 1, eventCount: { $size: "$deliveryEvents" } } }
];

const customersWithShipments = [
  { $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "customerId",
      as: "shipments"
  }},
  { $project: { customerName: 1, shipments: 1,
                shipmentCount: { $size: "$shipments" } } }
];

const carrierDelayStatistics = [
  { $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "carrierId",
      as: "shipments"
  }},
  { $unwind: "$shipments" },
  { $match: { "shipments.actualDeliveryDate": { $type: "date" },
              "shipments.expectedDeliveryDate": { $type: "date" } } },
  { $project: {
      carrierName: 1,
      delayDays: { $dateDiff: {
        startDate: "$shipments.expectedDeliveryDate",
        endDate: "$shipments.actualDeliveryDate",
        unit: "day"
      }}
  }},
  { $group: { _id: "$_id", carrierName: { $first: "$carrierName" },
              averageDelayDays: { $avg: "$delayDays" },
              shipmentCount: { $sum: 1 } } },
  { $sort: { averageDelayDays: -1 } }
];

// Example execution:
// db.shipments.aggregate(shipmentsWithEvents)
// db.customers.aggregate(customersWithShipments)
// db.carriers.aggregate(carrierDelayStatistics)
