SELECT
  ProductCD, 
  CASE
    WHEN TransactionAmt < 10 THEN 'Micro'
    WHEN TransactionAmt < 50 THEN 'Small'
    WHEN TransactionAmt < 100 THEN 'Medium'
    WHEN TransactionAmt < 500 THEN 'Large'
    ELSE 'Macro'
  END AS amt_bucket,
  count(*) as txns,
  sum(isFraud) as frauds,
  avg(isFraud) * 100 as fraud_pct,
  round(100*sum(sum(isFraud)) OVER (PARTITION BY ProductCD)
    / sum(count(*)) OVER (PARTITION BY ProductCD), 2) AS product_fraud_pct,
  FROM explore
  GROUP by ProductCD, amt_bucket
  ORDER by ProductCD, min(TransactionAmt);

