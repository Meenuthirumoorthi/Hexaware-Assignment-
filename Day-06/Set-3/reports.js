// ============================================================================
// Day 6 - Set 3: Telecom Usage and Billing Reporting (MongoDB 8.0 mongosh)
// File: reports.js
// Purpose: Three aggregation pipelines over 'usage_events' collection:
//   1. Hourly usage (call seconds & data MB)
//   2. Average session length by event type
//   3. Busiest cell tower
// ============================================================================

use("day6_telecom_db");

db.usage_events.drop();

db.usage_events.insertMany([
  { event_id: "E01", subscriber_id: 1, tower_id: "TWR-BLR-01", city: "Bengaluru", event_type: "DATA",  duration_sec: 1200, data_mb: 420, event_time: new Date("2026-12-20T09:10:00Z") },
  { event_id: "E02", subscriber_id: 2, tower_id: "TWR-BLR-01", city: "Bengaluru", event_type: "VOICE", duration_sec: 360,  data_mb: 0,   event_time: new Date("2026-12-20T09:25:00Z") },
  { event_id: "E03", subscriber_id: 3, tower_id: "TWR-BLR-02", city: "Bengaluru", event_type: "DATA",  duration_sec: 1800, data_mb: 680, event_time: new Date("2026-12-20T09:45:00Z") },
  { event_id: "E04", subscriber_id: 4, tower_id: "TWR-MUM-01", city: "Mumbai",    event_type: "DATA",  duration_sec: 900,  data_mb: 310, event_time: new Date("2026-12-20T14:05:00Z") },
  { event_id: "E05", subscriber_id: 5, tower_id: "TWR-MUM-01", city: "Mumbai",    event_type: "VOICE", duration_sec: 540,  data_mb: 0,   event_time: new Date("2026-12-20T14:20:00Z") },
  { event_id: "E06", subscriber_id: 7, tower_id: "TWR-DEL-01", city: "Delhi",     event_type: "DATA",  duration_sec: 2400, data_mb: 950, event_time: new Date("2026-12-20T18:10:00Z") },
  { event_id: "E07", subscriber_id: 8, tower_id: "TWR-DEL-01", city: "Delhi",     event_type: "VOICE", duration_sec: 420,  data_mb: 0,   event_time: new Date("2026-12-20T18:22:00Z") },
  { event_id: "E08", subscriber_id: 9, tower_id: "TWR-BLR-01", city: "Bengaluru", event_type: "DATA",  duration_sec: 2100, data_mb: 890, event_time: new Date("2026-12-20T18:35:00Z") },
  { event_id: "E09", subscriber_id: 1, tower_id: "TWR-BLR-01", city: "Bengaluru", event_type: "DATA",  duration_sec: 1500, data_mb: 510, event_time: new Date("2026-12-20T21:00:00Z") },
  { event_id: "E10", subscriber_id: 2, tower_id: "TWR-BLR-01", city: "Bengaluru", event_type: "VOICE", duration_sec: 480,  data_mb: 0,   event_time: new Date("2026-12-20T21:15:00Z") },
  { event_id: "E11", subscriber_id: 5, tower_id: "TWR-MUM-01", city: "Mumbai",    event_type: "DATA",  duration_sec: 1650, data_mb: 600, event_time: new Date("2026-12-20T21:30:00Z") },
  { event_id: "E12", subscriber_id: 7, tower_id: "TWR-DEL-01", city: "Delhi",     event_type: "DATA",  duration_sec: 1950, data_mb: 720, event_time: new Date("2026-12-20T21:45:00Z") }
]);

// Pipeline 1: Hourly Usage
print("\n=== Pipeline 1: Hourly Usage (UTC Hour) ===");
printjson(db.usage_events.aggregate([
  { $match: { duration_sec: { $gt: 0 } } },
  {
    $group: {
      _id: { $hour: "$event_time" },
      event_count: { $sum: 1 },
      total_duration_sec: { $sum: "$duration_sec" },
      total_data_mb: { $sum: "$data_mb" }
    }
  },
  {
    $project: {
      _id: 0,
      hour_utc: "$_id",
      event_count: 1,
      total_duration_sec: 1,
      total_data_mb: 1
    }
  },
  { $sort: { hour_utc: 1 } }
]).toArray());

// Pipeline 2: Average Session Length by Event Type
print("\n=== Pipeline 2: Average Session Length (Seconds) ===");
printjson(db.usage_events.aggregate([
  { $match: { duration_sec: { $gt: 0 } } },
  {
    $group: {
      _id: "$event_type",
      session_count: { $sum: 1 },
      avg_session_sec: { $avg: "$duration_sec" },
      max_session_sec: { $max: "$duration_sec" }
    }
  },
  {
    $project: {
      _id: 0,
      event_type: "$_id",
      session_count: 1,
      avg_session_sec: { $round: ["$avg_session_sec", 2] },
      max_session_sec: 1
    }
  },
  { $sort: { avg_session_sec: -1 } }
]).toArray());

// Pipeline 3: Busiest Cell Tower
print("\n=== Pipeline 3: Busiest Cell Tower ===");
printjson(db.usage_events.aggregate([
  { $match: { tower_id: { $exists: true } } },
  {
    $group: {
      _id: { tower_id: "$tower_id", city: "$city" },
      event_count: { $sum: 1 },
      total_duration_sec: { $sum: "$duration_sec" },
      total_data_mb: { $sum: "$data_mb" }
    }
  },
  {
    $project: {
      _id: 0,
      tower_id: "$_id.tower_id",
      city: "$_id.city",
      event_count: 1,
      total_duration_sec: 1,
      total_data_mb: 1
    }
  },
  { $sort: { event_count: -1, total_data_mb: -1 } },
  { $limit: 1 }
]).toArray());
