# Real-Time Card Fraud Detection Engine

Which card payments are fraud, can they be stopped before they go through, and can an AI agent settle the borderline ones?

**Status:** in development. The investigation and a first model are done; the rest is planned.

## Scope
| Part | What it does | Status |
|---|---|---|
| Investigate | Explore the IEEE-CIS fraud data (about 590k payments) in SQL and turn patterns into explainable rules | Done: [`sql/`](sql/) |
| Model | Gradient boosting, trained on earlier payments and tested on later ones | First version: [`model.py`](model.py) |
| Decide | An API that answers block, review or allow, with reasons | Planned |
| Attack | Change fraudster behaviour to get around the rules and measure what is still caught | Planned |
| Investigator agent | A Claude agent that looks into borderline payments and reports its evidence | Planned |
| Benchmark | The agent against Jev, a decision model, on accuracy, speed and cost | Planned |

## First results
Trained on months 1 to 4, scored on month 5 (3.4% of payments are fraud). Month 6 is held back for the final test.

| Share of payments flagged | Fraud caught | Flags that are fraud |
|---|---|---|
| 1% | 27% | 92% |
| 3.5% | 58% | 56% |
| 10% | 78% | 27% |

These flatter a live system: the data appears to mark a customer's later payments as fraud once one is reported, and it includes columns already engineered by the data provider.

## Stack
Python, SQL (DuckDB), scikit-learn, FastAPI, Redis

## Run it
Put `train_transaction.csv` and `train_identity.csv` in `data/`, then with [uv](https://docs.astral.sh/uv/):

```
uv run run.py sql/15_rules_scorecard.sql   # builds the database on first run
uv run model.py                            # trains and prints the results above
```

## Data
[IEEE-CIS Fraud Detection](https://www.kaggle.com/c/ieee-fraud-detection). The data is not included in this repo.
