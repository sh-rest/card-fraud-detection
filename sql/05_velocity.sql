WITH v AS (
  SELECT isFraud, ProductCD,
    count(*) OVER (
      PARTITION BY card_id ORDER BY TransactionDT
      RANGE BETWEEN 86400 PRECEDING AND 1 PRECEDING
    ) AS prior_24h
  FROM card
  WHERE card_id IS NOT NULL
)
SELECT ProductCD,
CASE
    WHEN prior_24h = 0 THEN '0'
    WHEN prior_24h <= 2 THEN '1-2'
    WHEN prior_24h <= 5 THEN '3-5'
    ELSE '6+'
  END AS velocity_bucket,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM v
GROUP BY ProductCD,velocity_bucket
ORDER BY ProductCD,min(prior_24h);