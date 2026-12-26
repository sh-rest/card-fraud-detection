# Card Fraud Detection System

Which card transactions are fraud, and can they be stopped as they happen without blocking good users?

**Status:** in development.

## Scope
- **Investigate:** explore the IEEE-CIS fraud dataset (about 590k transactions) in SQL.
- **Detect:** rules for card testing, rapid repeat use, unusual amounts, new or shared devices and mismatched details, plus a machine learning model. Both are tested on later transactions than they were built on.
- **Prevent:** an API that returns allow, review or block with reasons.
- **Challenge:** for each rule, how a fraudster could get around it.

## Stack
Python, SQL (DuckDB), LightGBM, FastAPI, Redis

## Data
[IEEE-CIS Fraud Detection](https://www.kaggle.com/c/ieee-fraud-detection). The data is not included in this repo.
