/*
DELIVERABLE: ranking_report.sql
Assumed Bookings(Booking_ID, Flight_ID, Passenger_ID, Fare)
*/
WITH PassengerFareReport AS
(
    SELECT
        Flight_ID,
        Passenger_ID,
        Fare,
        RANK() OVER
          (PARTITION BY Flight_ID ORDER BY Fare DESC) AS Fare_Rank,
        DENSE_RANK() OVER
          (PARTITION BY Flight_ID ORDER BY Fare DESC) AS Dense_Fare_Rank,
        SUM(Fare) OVER
          (PARTITION BY Flight_ID ORDER BY Fare, Booking_ID
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Running_Revenue
    FROM dbo.Bookings
)
SELECT
    Flight_ID,
    Passenger_ID,
    Fare,
    Fare_Rank,
    Dense_Fare_Rank,
    Running_Revenue
FROM PassengerFareReport
ORDER BY Flight_ID, Fare DESC, Passenger_ID;

/*
RANK: tied values share a rank and the next rank has a gap, e.g. 1, 1, 3.
DENSE_RANK: tied values share a rank but no gap follows, e.g. 1, 1, 2.
SUM() OVER calculates the running revenue within each flight.
*/
