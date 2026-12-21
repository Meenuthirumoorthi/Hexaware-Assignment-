// ============================================================================
// Day 6 - Set 2: Insurance Policy Reporting (MongoDB 8.0 mongosh script)
// File: reports.js
// Purpose: Three aggregation pipelines on 'claims_notes' collection:
//   1. Claims per status
//   2. Average settlement time (days)
//   3. Top three damage categories
// ============================================================================

use("day6_insurance_db");

db.claims_notes.drop();

db.claims_notes.insertMany([
  { claim_id: "CLM-501", policy_number: "POL-HLTH-100123", status: "Settled",  damage_category: "Hospitalization", filed_at: new Date("2026-11-10"), settled_at: new Date("2026-11-18"), approved_amount: 12000 },
  { claim_id: "CLM-502", policy_number: "POL-MOTR-100234", status: "Settled",  damage_category: "Collision",       filed_at: new Date("2026-11-25"), settled_at: new Date("2026-12-01"), approved_amount: 7500 },
  { claim_id: "CLM-503", policy_number: "POL-HLTH-100456", status: "Settled",  damage_category: "Hospitalization", filed_at: new Date("2026-08-10"), settled_at: new Date("2026-08-22"), approved_amount: 18000 },
  { claim_id: "CLM-504", policy_number: "POL-HOME-100567", status: "Approved", damage_category: "Water Damage",    filed_at: new Date("2026-12-08"), settled_at: null,                     approved_amount: 6000 },
  { claim_id: "CLM-505", policy_number: "POL-HLTH-100789", status: "Settled",  damage_category: "Hospitalization", filed_at: new Date("2026-09-15"), settled_at: new Date("2026-09-25"), approved_amount: 24000 },
  { claim_id: "CLM-506", policy_number: "POL-MOTR-100234", status: "InReview", damage_category: "Windshield",      filed_at: new Date("2026-12-14"), settled_at: null,                     approved_amount: 0 },
  { claim_id: "CLM-507", policy_number: "POL-MOTR-100890", status: "Settled",  damage_category: "Collision",       filed_at: new Date("2026-12-02"), settled_at: new Date("2026-12-06"), approved_amount: 9500 },
  { claim_id: "CLM-508", policy_number: "POL-HOME-100567", status: "Rejected", damage_category: "Theft",           filed_at: new Date("2026-11-28"), settled_at: null,                     approved_amount: 0 },
  { claim_id: "CLM-509", policy_number: "POL-MOTR-100999", status: "InReview", damage_category: "Collision",       filed_at: new Date("2026-12-16"), settled_at: null,                     approved_amount: 0 },
  { claim_id: "CLM-510", policy_number: "POL-HOME-100567", status: "Settled",  damage_category: "Water Damage",    filed_at: new Date("2026-10-01"), settled_at: new Date("2026-10-09"), approved_amount: 11000 }
]);

// Pipeline 1: Claims per status
print("\n=== Pipeline 1: Claims per Status ===");
printjson(db.claims_notes.aggregate([
  {
    $group: {
      _id: "$status",
      claim_count: { $sum: 1 },
      total_approved: { $sum: "$approved_amount" }
    }
  },
  {
    $project: {
      _id: 0,
      status: "$_id",
      claim_count: 1,
      total_approved: 1
    }
  },
  { $sort: { claim_count: -1, status: 1 } }
]).toArray());

// Pipeline 2: Average settlement time (in days) for Settled claims
print("\n=== Pipeline 2: Average Settlement Time (Days) ===");
printjson(db.claims_notes.aggregate([
  { $match: { status: "Settled", settled_at: { $ne: null } } },
  {
    $project: {
      damage_category: 1,
      settlement_days: {
        $dateDiff: { startDate: "$filed_at", endDate: "$settled_at", unit: "day" }
      }
    }
  },
  {
    $group: {
      _id: "$damage_category",
      settled_claims: { $sum: 1 },
      avg_settlement_days: { $avg: "$settlement_days" }
    }
  },
  {
    $project: {
      _id: 0,
      damage_category: "$_id",
      settled_claims: 1,
      avg_settlement_days: { $round: ["$avg_settlement_days", 2] }
    }
  },
  { $sort: { avg_settlement_days: 1 } }
]).toArray());

// Pipeline 3: Top Three Damage Categories
print("\n=== Pipeline 3: Top Three Damage Categories ===");
printjson(db.claims_notes.aggregate([
  { $match: { damage_category: { $exists: true, $ne: null } } },
  {
    $group: {
      _id: "$damage_category",
      claim_count: { $sum: 1 },
      total_approved: { $sum: "$approved_amount" }
    }
  },
  {
    $project: {
      _id: 0,
      damage_category: "$_id",
      claim_count: 1,
      total_approved: 1
    }
  },
  { $sort: { claim_count: -1, total_approved: -1 } },
  { $limit: 3 }
]).toArray());
