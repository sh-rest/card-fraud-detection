-- Rule 4: a device this card has not used before
WITH dev AS (
  SELECT c.*, concat_ws('|', i.DeviceInfo, i.id_30, i.id_31, i.id_33) AS device
  FROM card c JOIN identity i USING (TransactionID)
  WHERE i.DeviceInfo IS NOT NULL
),
v AS (
  SELECT isFraud, ProductCD,
    count(*) OVER (PARTITION BY card_id ORDER BY TransactionDT RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS card_history,
    count(*) OVER (PARTITION BY card_id, device ORDER BY TransactionDT RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS device_history
  FROM dev WHERE card_id IS NOT NULL
),
f AS (
  SELECT *, CASE WHEN card_history = 0 THEN 'a: first seen card'
                 WHEN device_history = 0 THEN 'b: new device'
                 ELSE 'c: known device' END AS bucket
  FROM v
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
