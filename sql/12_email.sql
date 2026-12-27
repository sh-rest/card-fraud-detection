-- Rule 6: purchaser vs recipient email domain
WITH f AS (
  SELECT isFraud, ProductCD,
    CASE WHEN R_emaildomain IS NULL THEN 'a: no recipient'
         WHEN P_emaildomain IS NULL THEN 'b: no purchaser'
         WHEN P_emaildomain = R_emaildomain THEN 'c: same domain'
         ELSE 'd: different domain' END AS bucket
  FROM explore
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
