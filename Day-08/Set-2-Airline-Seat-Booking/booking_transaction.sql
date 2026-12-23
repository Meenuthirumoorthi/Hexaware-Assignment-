/*
DELIVERABLE: booking_transaction.sql
Assumed tables:
Seats(Flight_ID, Seat_No, Status)
Bookings(Booking_ID IDENTITY PRIMARY KEY, Flight_ID, Seat_No, Passenger_ID, Fare)

For a real schema, add a UNIQUE constraint on (Flight_ID, Seat_No) in Bookings
or model seat occupancy with a unique key so duplicate bookings are prevented.
*/
DECLARE @FlightID INT = 10,
        @SeatNo VARCHAR(10) = '12A',
        @PassengerID INT = 501,
        @Fare DECIMAL(10,2) = 4500.00;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Conditional update prevents two sessions from both reserving an available seat.
    UPDATE dbo.Seats WITH (UPDLOCK, HOLDLOCK)
    SET Status = 'Booked'
    WHERE Flight_ID = @FlightID
      AND Seat_No = @SeatNo
      AND Status = 'Available';

    IF @@ROWCOUNT <> 1
        THROW 50100, 'Seat is not available.', 1;

    INSERT INTO dbo.Bookings(Flight_ID, Seat_No, Passenger_ID, Fare)
    VALUES (@FlightID, @SeatNo, @PassengerID, @Fare);

    COMMIT TRANSACTION;
    PRINT 'Seat booked successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

/*
Two-session test:
1. Open this script in two SSMS windows.
2. Use the same Flight_ID and Seat_No in both.
3. Start both requests close together.
4. The first successful update books the seat.
5. The other request waits/rechecks and updates zero rows, then raises
   'Seat is not available'. Only one booking should be inserted.

Compare isolation levels by running the seat check in transactions with
READ COMMITTED and SERIALIZABLE. SERIALIZABLE holds key-range protection
for qualifying reads until transaction end. Exact blocking/deadlock results
depend on indexes and query shape; the conditional UPDATE and unique
constraint are the important safeguards.
*/
