-- Query 1: Retrieve quote summary with insured and broker information

SELECT
    q.QuoteId,
    i.BusinessName,
    CONCAT(b.BrokerFName, ' ', b.BrokerLName) AS BrokerFullName,
    q.Status,
    q.QuoteDate,
    q.EffDate,
    q.ExpDate
FROM Insured i
INNER JOIN Quotes q
    ON i.InsuredId = q.InsuredId
INNER JOIN Brokers b
    ON b.BrokerId = q.BrokerId
ORDER BY q.QuoteDate DESC;

-- Query 2: Calculate total premium and coverage count per quote

SELECT
    q.QuoteId,
    q.Status,
    COUNT(qc.CoverageId) AS CoverageCount,
    SUM(qc.Premium) AS TotalPremium
FROM Quotes q
INNER JOIN QuoteCoverages qc
    ON q.QuoteId = qc.QuoteId
GROUP BY q.QuoteId, q.Status
ORDER BY TotalPremium DESC;

-- Query 3: Identify insured businesses without quotes

SELECT
    i.InsuredId,
    i.BusinessName,
    i.Email,
    i.Phone
FROM Insured i
LEFT JOIN Quotes q
    ON i.InsuredId = q.InsuredId
WHERE q.QuoteId IS NULL
ORDER BY i.BusinessName ASC;

-- Query 4: Identify quotes with above-average total premiums

SELECT
    q.QuoteId,
    q.Status,
    SUM(qc.Premium) AS TotalPremium
FROM Quotes q
INNER JOIN QuoteCoverages qc
    ON q.QuoteId = qc.QuoteId
GROUP BY q.QuoteId, q.Status
HAVING SUM(qc.Premium) > (
    SELECT AVG(TotalPremium)
    FROM (
        SELECT
            QuoteId,
            SUM(Premium) AS TotalPremium
        FROM QuoteCoverages
        GROUP BY QuoteId
    ) AS QuoteTotals
)
ORDER BY TotalPremium DESC;

-- Query 5: Broker performance reporting using a CTE

WITH QuoteTotals AS (
    SELECT
        QuoteId,
        SUM(Premium) AS TotalPremium
    FROM QuoteCoverages
    GROUP BY QuoteId
)
SELECT
    b.BrokerId,
    CONCAT(b.BrokerFName, ' ', b.BrokerLName) AS BrokerFullName,
    COUNT(q.QuoteId) AS QuoteCount,
    SUM(qt.TotalPremium) AS TotalQuotedPremium,
    AVG(qt.TotalPremium) AS AverageQuotePremium
FROM Quotes q
INNER JOIN Brokers b
    ON b.BrokerId = q.BrokerId
INNER JOIN QuoteTotals qt
    ON q.QuoteId = qt.QuoteId
GROUP BY
    b.BrokerId,
    b.BrokerFName,
    b.BrokerLName
ORDER BY TotalQuotedPremium DESC;

-- Query 6: Rank brokers by total quoted premium

WITH QuoteTotals AS (
    SELECT
        QuoteId,
        SUM(Premium) AS TotalPremium
    FROM QuoteCoverages
    GROUP BY QuoteId
)
SELECT
    b.BrokerId,
    CONCAT(b.BrokerFName, ' ', b.BrokerLName) AS BrokerFullName,
    COUNT(q.QuoteId) AS QuoteCount,
    SUM(qt.TotalPremium) AS TotalQuotedPremium,
    RANK() OVER (
        ORDER BY SUM(qt.TotalPremium) DESC
    ) AS BrokerRank
FROM Quotes q
INNER JOIN Brokers b
    ON b.BrokerId = q.BrokerId
INNER JOIN QuoteTotals qt
    ON q.QuoteId = qt.QuoteId
GROUP BY
    b.BrokerId,
    b.BrokerFName,
    b.BrokerLName
ORDER BY BrokerRank ASC;

-- Query 7: Calculate broker commissions and net policy premiums

SELECT
    p.PolicyNumber,
    CONCAT(b.BrokerFName, ' ', b.BrokerLName) AS BrokerFullName,
    p.Premium,
    p.CommissionRate,
    ROUND(p.Premium * (p.CommissionRate / 100.0), 2)
        AS CommissionAmount,
    ROUND(p.Premium - ROUND(p.Premium * (p.CommissionRate / 100.0), 2), 2)
        AS NetPremium
FROM Policies p
INNER JOIN Quotes q
    ON p.QuoteId = q.QuoteId
INNER JOIN Brokers b
    ON q.BrokerId = b.BrokerId;