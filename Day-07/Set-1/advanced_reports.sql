/*
DAY 7 - SET 1: LOGISTICS SHIPMENT ANALYSIS
SQL SERVER 2025

Assumed tables:
Customers(CustomerID, CustomerName)
Hubs(HubID, HubName)
Carriers(CarrierID, CarrierName)
Employees(EmployeeID, EmployeeName, SupervisorID)
Shipments(ShipmentID, CustomerID, OriginHubID, DestinationHubID,
          CarrierID, EmployeeID, ShipDate, DeliveryDate,
          ExpectedDeliveryDate, ShippingCost)
DeliveryEvents(EventID, ShipmentID, EventDate, EventType, Notes)
*/

-- 1. Shipments delayed by more than two days with carrier and hub names.
SELECT
    s.ShipmentID,
    c.CarrierName,
    oh.HubName AS OriginHub,
    dh.HubName AS DestinationHub,
    DATEDIFF(DAY, s.ExpectedDeliveryDate, s.DeliveryDate) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c ON s.CarrierID = c.CarrierID
INNER JOIN Hubs oh ON s.OriginHubID = oh.HubID
INNER JOIN Hubs dh ON s.DestinationHubID = dh.HubID
WHERE s.DeliveryDate > DATEADD(DAY, 2, s.ExpectedDeliveryDate);


-- 2. Hubs with no outbound shipments.
SELECT
    h.HubID,
    h.HubName
FROM Hubs h
LEFT JOIN Shipments s ON h.HubID = s.OriginHubID
WHERE s.ShipmentID IS NULL;


-- 3. Employees and their supervisors using SELF JOIN.
SELECT
    e.EmployeeID,
    e.EmployeeName AS Employee,
    m.EmployeeName AS Supervisor
FROM Employees e
LEFT JOIN Employees m ON e.SupervisorID = m.EmployeeID;


-- 4. Display all shipments and all delivery events using FULL OUTER JOIN.
SELECT
    s.ShipmentID,
    s.ShipDate,
    d.EventID,
    d.EventDate,
    d.EventType
FROM Shipments s
FULL OUTER JOIN DeliveryEvents d
    ON s.ShipmentID = d.ShipmentID;


-- 5. Customers who have shipped to every hub using NOT EXISTS.
SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
          AND s.DestinationHubID = h.HubID
    )
);


-- 6. Carriers whose average delay is above the overall average delay.
SELECT
    c.CarrierID,
    c.CarrierName,
    AVG(CAST(DATEDIFF(DAY,
        s.ExpectedDeliveryDate,
        s.DeliveryDate) AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
INNER JOIN Shipments s
    ON c.CarrierID = s.CarrierID
WHERE s.DeliveryDate IS NOT NULL
  AND s.ExpectedDeliveryDate IS NOT NULL
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(CAST(DATEDIFF(DAY,
        s.ExpectedDeliveryDate,
        s.DeliveryDate) AS DECIMAL(10,2)))
    > (
        SELECT AVG(CAST(DATEDIFF(DAY,
            ExpectedDeliveryDate,
            DeliveryDate) AS DECIMAL(10,2)))
        FROM Shipments
        WHERE DeliveryDate IS NOT NULL
          AND ExpectedDeliveryDate IS NOT NULL
    );


-- 7. Find customers who shipped to hubs using IN.
SELECT
    CustomerID,
    CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Shipments
    WHERE DestinationHubID IN (
        SELECT HubID FROM Hubs
    )
);


-- 8. Find customers who have at least one shipment using EXISTS.
SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Shipments s
    WHERE s.CustomerID = c.CustomerID
);


-- 9. Rewrite the EXISTS query using INNER JOIN.
SELECT DISTINCT
    c.CustomerID,
    c.CustomerName
FROM Customers c
INNER JOIN Shipments s
    ON c.CustomerID = s.CustomerID;


-- 10. Find shipments whose cost is greater than ALL shipment costs
-- from a selected origin hub.
DECLARE @CompareHubID INT = 1;

SELECT
    ShipmentID,
    ShippingCost
FROM Shipments
WHERE ShippingCost > ALL (
    SELECT ShippingCost
    FROM Shipments
    WHERE OriginHubID = @CompareHubID
      AND ShippingCost IS NOT NULL
);


-- NESTED SUBQUERY:
-- Find the second-highest distinct shipping cost per hub.
SELECT
    h.HubID,
    h.HubName,
    (
        SELECT MAX(s1.ShippingCost)
        FROM Shipments s1
        WHERE s1.OriginHubID = h.HubID
          AND s1.ShippingCost < (
              SELECT MAX(s2.ShippingCost)
              FROM Shipments s2
              WHERE s2.OriginHubID = h.HubID
          )
    ) AS SecondHighestShippingCost
FROM Hubs h;


SELECT
    c.CarrierID,
    c.CarrierName,
    AVG(CAST(DATEDIFF(DAY,
        s.ExpectedDeliveryDate,
        s.DeliveryDate) AS DECIMAL(10,2))) AS AverageDelay
FROM Carriers c
INNER JOIN Shipments s
    ON c.CarrierID = s.CarrierID
WHERE s.DeliveryDate IS NOT NULL
  AND s.ExpectedDeliveryDate IS NOT NULL
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(CAST(DATEDIFF(DAY,
        s.ExpectedDeliveryDate,
        s.DeliveryDate) AS DECIMAL(10,2)))
    > ANY (
        SELECT AVG(CAST(DATEDIFF(DAY,
            ExpectedDeliveryDate,
            DeliveryDate) AS DECIMAL(10,2)))
        FROM Shipments
        WHERE DeliveryDate IS NOT NULL
          AND ExpectedDeliveryDate IS NOT NULL
        GROUP BY CarrierID
    );
