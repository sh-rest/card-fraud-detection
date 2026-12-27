-- Rule 7: distance field (dist1), mostly filled for product W
WITH f AS (
  SELECT isFraud, ProductCD,
    CASE WHEN dist1 IS NULL THEN 'a: unknown' WHEN dist1 < 10 THEN 'b: <10'
         WHEN dist1 < 100 THEN 'c: 10-100' ELSE 'd: 100+' END AS bucket
  FROM explore
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
