-- Rule 5: one device used by many cards in the past 7 days
WITH dev AS (
  SELECT c.*, concat_ws('|', i.DeviceInfo, i.id_30, i.id_31, i.id_33) AS device
  FROM card c JOIN identity i USING (TransactionID)
  WHERE i.DeviceInfo IS NOT NULL
),
v AS (
  SELECT isFraud, ProductCD,
    count(DISTINCT card_id) OVER (PARTITION BY device ORDER BY TransactionDT RANGE BETWEEN 604800 PRECEDING AND 1 PRECEDING) AS cards_7d
  FROM dev
),
f AS (
  SELECT *, CASE WHEN cards_7d = 0 THEN 'a: 0' WHEN cards_7d <= 2 THEN 'b: 1-2'
                 WHEN cards_7d <= 10 THEN 'c: 3-10' ELSE 'd: 11+' END AS bucket
  FROM v
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
