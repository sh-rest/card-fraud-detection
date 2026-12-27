SELECT card1, addr1, count(*) AS txns, sum(isFraud) AS frauds, avg(isFraud)*100 as fraud_pct,
FROM explore
GROUP BY card1, addr1
ORDER BY txns DESC
LIMIT 20;
