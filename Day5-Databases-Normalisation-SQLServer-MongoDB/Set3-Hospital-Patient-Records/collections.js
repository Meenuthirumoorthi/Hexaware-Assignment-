// Day 5 - Set 3: Hospital Clinical Notes
// Run in mongosh. Creates a validated collection and inserts two document shapes.

const hospitalDB = db.getSiblingDB("HospitalNotesDB");

// Recreate this assignment's sample collection.
// WARNING: Existing clinicalNotes collection in HospitalNotesDB will be dropped.
if (hospitalDB.getCollectionNames().includes("clinicalNotes")) {
    hospitalDB.clinicalNotes.drop();
}

hospitalDB.createCollection("clinicalNotes", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: ["patient_id", "diagnosis", "created_at"],
            properties: {
                patient_id: { bsonType: "string" },
                diagnosis: { bsonType: "string", minLength: 1 },
                created_at: { bsonType: "date" },
                doctor_id: { bsonType: "string" },
                note_type: { bsonType: "string" },
                symptoms: { bsonType: "array", items: { bsonType: "string" } },
                observations: { bsonType: "object" },
                treatment_plan: { bsonType: "string" },
                follow_up_required: { bsonType: "bool" },
                lab_results: { bsonType: "array" }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});

// Two different document shapes are intentional.
// Shape 1: symptoms and observations.
hospitalDB.clinicalNotes.insertOne({
    patient_id: "PAT001",
    doctor_id: "DOC001",
    diagnosis: "Hypertension",
    note_type: "consultation",
    symptoms: ["headache", "dizziness"],
    observations: {
        blood_pressure: "150/95",
        pulse_rate: 88
    },
    treatment_plan: "Monitor blood pressure and follow prescribed medication.",
    follow_up_required: true,
    created_at: ISODate("2026-12-10T09:00:00Z")
});

// Shape 2: lab results and treatment details.
hospitalDB.clinicalNotes.insertOne({
    patient_id: "PAT002",
    doctor_id: "DOC002",
    diagnosis: "Type 2 Diabetes",
    note_type: "lab-review",
    lab_results: [
        { test: "Fasting glucose", value: 145, unit: "mg/dL" },
        { test: "HbA1c", value: 7.2, unit: "%" }
    ],
    treatment_plan: "Dietary guidance and follow-up testing.",
    follow_up_required: true,
    created_at: ISODate("2026-12-11T10:30:00Z")
});

print("All clinical notes:");
hospitalDB.clinicalNotes.find().forEach(printjson);

print("Notes matching diagnosis: Hypertension");
hospitalDB.clinicalNotes.find({
    diagnosis: "Hypertension"
}).forEach(printjson);

print("Notes matching diagnosis: Type 2 Diabetes");
hospitalDB.clinicalNotes.find({
    diagnosis: "Type 2 Diabetes"
}).forEach(printjson);
