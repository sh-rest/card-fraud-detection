WITH v AS (
  SELECT isFraud, ProductCD,
    count(*) OVER (
      PARTITION BY card_id ORDER BY TransactionDT
      RANGE BETWEEN 86400 PRECEDING AND 1 PRECEDING
    ) AS prior_24h
  FROM card
  WHERE card_id IS NOT NULL
),
f AS (
  SELECT isFraud,
    (ProductCD IN ('W','S') AND prior_24h >= 4) AS flagged
  FROM v
)
SELECT
  flagged,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct,
  round(100 * sum(isFraud) / sum(sum(isFraud)) OVER (), 2) AS share_of_all_fraud_pct
FROM f
GROUP BY flagged
ORDER BY flagged;