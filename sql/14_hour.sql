-- Rule 8: hour of day (relative: TransactionDT has no real clock time)
WITH f AS (
  SELECT isFraud, ProductCD,
    CASE (TransactionDT // 3600 % 24) // 6 WHEN 0 THEN 'a: 0-5' WHEN 1 THEN 'b: 6-11'
         WHEN 2 THEN 'c: 12-17' ELSE 'd: 18-23' END AS bucket
  FROM explore
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
