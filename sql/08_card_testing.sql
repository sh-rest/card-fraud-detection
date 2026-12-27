WITH v AS (
  SELECT isFraud, ProductCD, TransactionAmt,
    count(*) FILTER (WHERE TransactionAmt < 10) OVER (
      PARTITION BY card_id ORDER BY TransactionDT
      RANGE BETWEEN 86400 PRECEDING AND 1 PRECEDING
    ) AS small_prior
  FROM card
  WHERE card_id IS NOT NULL
)
SELECT
  ProductCD,
  small_prior > 0 AS had_small,
  TransactionAmt >= 100 AS big_now,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM v
GROUP BY ProductCD, had_small, big_now
ORDER BY ProductCD, had_small, big_now;