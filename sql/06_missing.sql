SELECT
  ProductCD,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct,
  addr1 IS NULL AS no_address, D1 IS NULL AS no_d1
FROM explore
GROUP BY 
  ProductCD,
  no_address,
  no_d1,
ORDER BY ProductCD, no_address,no_d1
