"""Check that the numbers quoted in the README still come out of the SQL."""
import sqlite3
from pathlib import Path

db = sqlite3.connect("funnel.db")
q = lambda name: db.execute(Path(f"sql/{name}.sql").read_text()).fetchall()

before, after, mix, rate = q("03_mix_or_rate")[0]
assert (round(before, 1), round(after, 1)) == (10.8, 7.1)
assert (round(mix, 1), round(rate, 1)) == (-1.8, -1.9)
assert abs(before + mix + rate - after) < 0.03

step = {(p, v, u): pct for p, v, u, _, pct in q("04_who_is_affected")}
assert step["Android", "5.1", "existing"] == 40.9
assert step["Android", "5.2", "existing"] == 21.2
assert step["iOS", "5.1", "existing"] == 38.5
assert step["iOS", "5.2", "existing"] == 40.8

assert round(sum(row[3] for row in q("05_orders_lost")), -1) == 930
print("README numbers match the SQL")
