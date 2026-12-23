// DELIVERABLE: booking_txn.js
// Run in mongosh. Assumes AirlineDB.seats and AirlineDB.bookings collections.
const session = db.getMongo().startSession();

try {
  const airlineDB = session.getDatabase("AirlineDB");
  session.startTransaction();

  const seatUpdate = airlineDB.seats.updateOne(
    { flight_id: 10, seat_no: "12A", status: "Available" },
    { $set: { status: "Booked" } }
  );

  if (seatUpdate.matchedCount !== 1) {
    throw new Error("Seat is already booked or does not exist");
  }

  airlineDB.bookings.insertOne({
    flight_id: 10,
    seat_no: "12A",
    passenger_id: 501,
    fare: 4500,
    booked_at: new Date()
  });

  session.commitTransaction();
  print("Booking committed");
} catch (e) {
  session.abortTransaction();
  print("Booking aborted: " + e.message);
} finally {
  session.endSession();
}
