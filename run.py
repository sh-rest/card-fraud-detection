# /// script
# dependencies = ["duckdb", "pandas"]
# ///
"""uv run run.py sql/01_amount.sql  (builds fraud.duckdb on first run)"""
import sys
from pathlib import Path
import duckdb

con = duckdb.connect("fraud.duckdb")
if not con.execute("select 1 from duckdb_tables() where table_name = 'txn'").fetchall():
    con.execute("begin")
    for name, file in [("txn", "train_transaction"), ("identity", "train_identity")]:
        con.execute(f"create table {name} as select * from read_csv('data/{file}.csv', sample_size=-1)")
    # month 1..6, 30.5 days each, counted from the first transaction
    con.execute("""create view txn_month as
        select *, 1 + floor((TransactionDT - (select min(TransactionDT) from txn)) / (86400 * 30.5))::int as month
        from txn""")
    con.execute("create view explore as select * from txn_month where month <= 4")  # months 5-6 stay unseen
    con.execute("commit")

# card_id: best guess at "same card" (D1 = days since the card was first seen)
con.execute("""create or replace view card as
    select *, case when D1 is not null
        then concat_ws('_', card1, coalesce(addr1, -1), floor(TransactionDT / 86400) - D1) end as card_id
    from explore""")

if len(sys.argv) > 1:
    print(con.sql(Path(sys.argv[1]).read_text()).df().to_string(index=False))
else:
    print(con.sql("select month, count(*) as rows from txn_month group by month order by month").df().to_string(index=False))
