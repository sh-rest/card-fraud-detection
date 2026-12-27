SELECT 
  card1, 
  addr1,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  avg(isFraud)*100 as fraud_pct,
  floor(TransactionDt/86400) - D1 AS first_seen_day
FROM explore
WHERE addr1 IS NOT NULL AND D1 IS NOT NULL
GROUP BY card1, addr1, first_seen_day
ORDER BY txns DESC
LIMIT 20;
