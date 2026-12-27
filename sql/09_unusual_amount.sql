-- Rule 3: amount far above the card's own average (needs 3+ earlier payments)
WITH v AS (
  SELECT isFraud, ProductCD, TransactionAmt,
    avg(TransactionAmt) OVER w AS usual_amt, count(*) OVER w AS history
  FROM card WHERE card_id IS NOT NULL
  WINDOW w AS (PARTITION BY card_id ORDER BY TransactionDT RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
),
f AS (
  SELECT *, CASE WHEN TransactionAmt / usual_amt < 1 THEN 'a: <1x'
                 WHEN TransactionAmt / usual_amt < 2 THEN 'b: 1-2x'
                 WHEN TransactionAmt / usual_amt < 5 THEN 'c: 2-5x'
                 ELSE 'd: 5x+' END AS bucket
  FROM v WHERE history >= 3
)
SELECT ProductCD, bucket, count(*) AS txns, sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM f
GROUP BY ProductCD, bucket
ORDER BY ProductCD, bucket;
