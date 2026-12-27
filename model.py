# /// script
# dependencies = ["duckdb", "pandas", "scikit-learn"]
# ///
"""First model: train on months 1-4, score month 5. Month 6 stays unseen. uv run model.py"""
import duckdb, pandas as pd
from sklearn.metrics import average_precision_score, roc_auc_score
from sklearn.ensemble import HistGradientBoostingClassifier

# every engineered signal looks only at earlier payments, never at labels
SQL = """
with base as (
  select t.*, i.* exclude (TransactionID),
    case when D1 is not null then concat_ws('_', card1, coalesce(addr1,-1), floor(TransactionDT/86400)-D1) end as card_id,
    case when DeviceInfo is not null then concat_ws('|', DeviceInfo, id_30, id_31, id_33) end as device
  from txn_month t left join identity i using (TransactionID) where month <= 5
),
c as (
  select TransactionID,
    count(*) over day as sig_prior_24h, count(*) over past as sig_history,
    TransactionAmt / avg(TransactionAmt) over past as sig_amt_ratio,
    TransactionDT - max(TransactionDT) over past as sig_gap
  from base where card_id is not null
  window day as (partition by card_id order by TransactionDT range between 86400 preceding and 1 preceding),
         past as (partition by card_id order by TransactionDT range between unbounded preceding and 1 preceding)
),
d as (
  select TransactionID,
    count(distinct card_id) over w as link_cards_on_device,
    count(*) over w as link_device_txns
  from base where device is not null
  window w as (partition by device order by TransactionDT range between 604800 preceding and 1 preceding)
)
select base.*, sig_prior_24h, sig_history, sig_amt_ratio, sig_gap, link_cards_on_device, link_device_txns,
  TransactionDT // 3600 % 24 as sig_hour
from base left join c using (TransactionID) left join d using (TransactionID)
order by TransactionID
"""

df = duckdb.connect("fraud.duckdb", read_only=True).sql(SQL).df()
product = df.ProductCD.copy()  # keep the letters for the rules
for col in df.columns:
    if not pd.api.types.is_numeric_dtype(df[col]):
        df[col] = df[col].astype("category").cat.codes
train, test = df[df.month <= 4], df[df.month == 5]
drop = ["isFraud", "TransactionID", "TransactionDT", "month", "card_id", "device"]
all_cols = [c for c in df.columns if c not in drop]
raw = [c for c in all_cols if not c.startswith(("sig_", "link_"))]

def report(name, score):
    y = test.isFraud.to_numpy()
    order = score.argsort()[::-1]
    line = f"{name:28} PR-AUC {average_precision_score(y, score):.3f}  ROC-AUC {roc_auc_score(y, score):.3f}"
    for pct in (1, 3.5, 10):
        top = order[: int(len(y) * pct / 100)]
        line += f" | top {pct}%: recall {y[top].sum() / y.sum():.1%} precision {y[top].mean():.1%}"
    print(line)

for name, cols in [("raw fields", raw), ("raw + behaviour + links", all_cols)]:
    m = HistGradientBoostingClassifier(learning_rate=0.05, max_iter=500, max_leaf_nodes=127, min_samples_leaf=100,
                                       max_features=0.6, early_stopping=False, random_state=1)
    m.fit(train[cols], train.isFraud)
    report(name, m.predict_proba(test[cols])[:, 1])

# the same five rules, on month 5
P = product[test.index]
r = ((P.isin(["W", "S"]) & (test.sig_prior_24h >= 2))
     | ((P == "H") & (test.TransactionAmt >= 100))
     | (P.isin(["H", "S"]) & (test.sig_history >= 3) & (test.sig_amt_ratio >= 1))
     | ((P == "C") & test.link_cards_on_device.between(3, 10))
     | (P.isin(["C", "H"]) & test.sig_hour.between(6, 11)))
y = test.isFraud
print(f"rules on month 5: flagged {r.mean():.1%} recall {y[r].sum() / y.sum():.1%} precision {y[r].mean():.1%} base {y.mean():.2%}")
