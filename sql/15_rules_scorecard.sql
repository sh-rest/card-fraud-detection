-- Every kept rule on the same rows (months 1-4): flags, precision, recall
WITH base AS (
  SELECT c.TransactionID, c.ProductCD, c.TransactionAmt, c.TransactionDT, c.card_id, c.isFraud,
    concat_ws('|', i.DeviceInfo, i.id_30, i.id_31, i.id_33) AS device, i.DeviceInfo
  FROM card c LEFT JOIN identity i USING (TransactionID)
),
vel AS (
  SELECT TransactionID,
    count(*) OVER (PARTITION BY card_id ORDER BY TransactionDT RANGE BETWEEN 86400 PRECEDING AND 1 PRECEDING) AS prior_24h,
    count(*) OVER past AS history, avg(TransactionAmt) OVER past AS usual_amt
  FROM base WHERE card_id IS NOT NULL
  WINDOW past AS (PARTITION BY card_id ORDER BY TransactionDT RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
),
dev AS (
  SELECT TransactionID,
    count(DISTINCT card_id) OVER (PARTITION BY device ORDER BY TransactionDT RANGE BETWEEN 604800 PRECEDING AND 1 PRECEDING) AS cards_7d
  FROM base WHERE DeviceInfo IS NOT NULL
),
f AS (
  SELECT isFraud,
    coalesce(ProductCD IN ('W','S') AND prior_24h >= 2, false) AS r1,
    ProductCD = 'H' AND TransactionAmt >= 100 AS r2,
    coalesce(ProductCD IN ('H','S') AND history >= 3 AND TransactionAmt >= usual_amt, false) AS r3,
    coalesce(ProductCD = 'C' AND cards_7d BETWEEN 3 AND 10, false) AS r4,
    ProductCD IN ('C','H') AND (TransactionDT // 3600 % 24) BETWEEN 6 AND 11 AS r5
  FROM base LEFT JOIN vel USING (TransactionID) LEFT JOIN dev USING (TransactionID)
),
long AS (
  SELECT isFraud, unnest(['1 velocity','2 large H','3 above usual','4 shared device','5 quiet hours','any rule']) AS rule,
    unnest([r1, r2, r3, r4, r5, r1 OR r2 OR r3 OR r4 OR r5]) AS flagged
  FROM f
)
SELECT rule,
  count(*) FILTER (WHERE flagged) AS flagged,
  sum(isFraud) FILTER (WHERE flagged) AS caught,
  round(100 * avg(isFraud) FILTER (WHERE flagged), 2) AS precision_pct,
  round(100 * sum(isFraud) FILTER (WHERE flagged) / sum(isFraud), 2) AS recall_pct
FROM long GROUP BY rule ORDER BY rule;
