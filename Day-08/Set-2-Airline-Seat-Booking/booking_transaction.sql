/*
booking_transaction.sql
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


