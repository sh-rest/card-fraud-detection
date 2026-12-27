-- Question: does the fraud rate change with transaction amount? (months 1-4)
-- Table: explore. Columns: TransactionAmt, isFraud (0/1).
-- Show per amount bucket: number of transactions, number of frauds, fraud rate %.
SELECT
  CASE
    WHEN TransactionAmt < 10 THEN 'Micro'
    WHEN TransactionAmt BETWEEN 10 AND 50 THEN 'Small'
    WHEN TransactionAmt BETWEEN 50 AND 100 THEN 'Medium'
    WHEN TransactionAmt BETWEEN 100 AND 500 THEN 'Large'
    ELSE 'Macro'
  END AS amt_bucket,
  count(*) AS txns,
  sum(isFraud) AS frauds,
  round(100 * avg(isFraud), 2) AS fraud_rate_pct
FROM explore
GROUP BY amt_bucket
ORDER BY min(TransactionAmt);
