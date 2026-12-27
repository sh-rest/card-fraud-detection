WITH v AS (
  SELECT isFraud, ProductCD,
    count(*) OVER (
      PARTITION BY card_id ORDER BY TransactionDT
      RANGE BETWEEN 86400 PRECEDING AND 1 PRECEDING
    ) AS prior_24h
  FROM card
  WHERE card_id IS NOT NULL
),
t(threshold) AS (VALUES (2), (3), (4), (5)),          -- new
f AS (
  SELECT t.threshold, isFraud,
    (ProductCD IN ('W','S') AND prior_24h >= t.threshold) AS flagged
  FROM v CROSS JOIN t                            -- new
)
SELECT
  threshold,
  count(*) FILTER (WHERE flagged) AS flagged_txns,
  sum(isFraud) FILTER (WHERE flagged) AS frauds_caught,
  round(100 * avg(isFraud) FILTER (WHERE flagged), 2) AS precision_pct,
  round(100 * sum(isFraud) FILTER (WHERE flagged) / sum(isFraud), 2) AS recall_pct
FROM f
GROUP BY threshold
ORDER BY threshold;