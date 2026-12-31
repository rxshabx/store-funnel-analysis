"""Run every query in sql/ in order and print the results."""
import sqlite3
from pathlib import Path

db = sqlite3.connect("funnel.db")
for path in sorted(Path("sql").glob("*.sql")):
    cur = db.execute(path.read_text())
    rows = [[d[0] for d in cur.description]] + [[str(v) for v in row] for row in cur]
    widths = [max(len(row[i]) for row in rows) for i in range(len(rows[0]))]
    print(f"\n{path.name}")
    for row in rows:
        print("  " + "  ".join(v.ljust(w) for v, w in zip(row, widths)))
