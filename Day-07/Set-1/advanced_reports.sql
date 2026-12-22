/*
Day 7 - Set 1: Logistics Shipment Analysis
SQL Server 2025
Assumed tables:
Customers(CustomerID, CustomerName)
Hubs(HubID, HubName)
Carriers(CarrierID, CarrierName)
Employees(EmployeeID, EmployeeName, SupervisorID)
Shipments(ShipmentID, CustomerID, OriginHubID, DestinationHubID, CarrierID,
          EmployeeID, ShipDate, DeliveryDate, ExpectedDeliveryDate, ShippingCost)
DeliveryEvents(EventID, ShipmentID, EventDate, EventType, Notes)
*/
-- 1. Shipments delayed by more than two days with carrier and hub names (INNER JOIN).
SELECT s.ShipmentID, c.CarrierName, oh.HubName AS OriginHub,
       dh.HubName AS DestinationHub,
       DATEDIFF(DAY, s.ExpectedDeliveryDate, s.DeliveryDate) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c ON c.CarrierID = s.CarrierID
INNER JOIN Hubs oh ON oh.HubID = s.OriginHubID
INNER JOIN Hubs dh ON dh.HubID = s.DestinationHubID
WHERE s.DeliveryDate > DATEADD(DAY, 2, s.ExpectedDeliveryDate);

-- 2. Hubs with no outbound shipments (LEFT JOIN).
SELECT h.HubID, h.HubName
FROM Hubs h
LEFT JOIN Shipments s ON s.OriginHubID = h.HubID
WHERE s.ShipmentID IS NULL;

-- 3. Employees and their supervisors (self join).
SELECT e.EmployeeName AS Employee, m.EmployeeName AS Supervisor
FROM Employees e
LEFT JOIN Employees m ON m.EmployeeID = e.SupervisorID;

-- 4. All shipments, including shipments whose carrier record is missing (LEFT JOIN).
SELECT s.ShipmentID, c.CarrierName
FROM Shipments s LEFT JOIN Carriers c ON c.CarrierID = s.CarrierID;

-- 5. All hubs and their outbound shipment counts, including hubs with zero shipments (LEFT JOIN).
SELECT h.HubName, COUNT(s.ShipmentID) AS OutboundShipments
FROM Hubs h LEFT JOIN Shipments s ON s.OriginHubID = h.HubID
GROUP BY h.HubName;

-- 6. Customers who shipped to every hub (NOT EXISTS relational division).
SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1 FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
          AND s.DestinationHubID = h.HubID
    )
);

-- 7. Carriers whose average delay is above the overall average (ANY).
SELECT ca.CarrierID, ca.CarrierName,
       AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate, s.DeliveryDate) AS DECIMAL(10,2))) AS AvgDelay
FROM Carriers ca JOIN Shipments s ON s.CarrierID = ca.CarrierID
WHERE s.DeliveryDate IS NOT NULL
GROUP BY ca.CarrierID, ca.CarrierName
HAVING AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate, s.DeliveryDate) AS DECIMAL(10,2)))
       > ANY (
          SELECT AVG(CAST(DATEDIFF(DAY, x.ExpectedDeliveryDate, x.DeliveryDate) AS DECIMAL(10,2)))
          FROM Shipments x
          WHERE x.DeliveryDate IS NOT NULL
          GROUP BY x.CarrierID
       );

-- 8. Shipments costing more than ALL shipments from a selected origin hub (ALL).
DECLARE @CompareHubID INT = 1;
SELECT ShipmentID, ShippingCost
FROM Shipments
WHERE ShippingCost > ALL (
    SELECT ShippingCost FROM Shipments
    WHERE OriginHubID = @CompareHubID AND ShippingCost IS NOT NULL
);

-- 9. Rewrite a subquery as a join: customers who have at least one shipment (EXISTS form).
SELECT c.CustomerID, c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Shipments s WHERE s.CustomerID = c.CustomerID);

-- 10. Equivalent join form; DISTINCT avoids duplicate customers.
SELECT DISTINCT c.CustomerID, c.CustomerName
FROM Customers c
INNER JOIN Shipments s ON s.CustomerID = c.CustomerID;

-- Nested subquery: second-highest distinct shipping cost per hub.
SELECT h.HubID, h.HubName,
       (SELECT MAX(s1.ShippingCost)
        FROM Shipments s1
        WHERE s1.OriginHubID = h.HubID
          AND s1.ShippingCost <
              (SELECT MAX(s2.ShippingCost)
               FROM Shipments s2
               WHERE s2.OriginHubID = h.HubID)
       ) AS SecondHighestShippingCost
FROM Hubs h;
