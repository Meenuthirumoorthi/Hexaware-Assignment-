/*
Assumed tables:
Subscribers(SubscriberID, SubscriberName, Phone, AccountType, Balance, PlanID, ValidUntil)
Recharges(RechargeID, SubscriberID, RechargeDate, Amount, PlanName)
Postpaid rows have AccountType = 'Postpaid'.
*/
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers
AS
SELECT SubscriberID, SubscriberName, Phone, Balance, PlanID, ValidUntil
FROM dbo.Subscribers
WHERE AccountType = 'Prepaid';
GO

CREATE OR ALTER VIEW dbo.vw_recharge_summary
AS
SELECT s.SubscriberID, s.SubscriberName,
       COUNT(r.RechargeID) AS RechargeCount,
       ISNULL(SUM(r.Amount), 0) AS TotalRecharged,
       MAX(r.RechargeDate) AS LastRechargeDate
FROM dbo.Subscribers AS s
LEFT JOIN dbo.Recharges AS r ON r.SubscriberID = s.SubscriberID
WHERE s.AccountType = 'Prepaid'
GROUP BY s.SubscriberID, s.SubscriberName;
GO

-- Row-level hiding: the view filters out postpaid subscribers.
-- Grant application users SELECT on the view, not direct access to Subscribers:
-- GRANT SELECT ON dbo.vw_prepaid_subscribers TO [YourDatabaseUser];
-- Do not grant that user unrestricted SELECT on dbo.Subscribers.
