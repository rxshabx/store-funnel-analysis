"""Create funnel.db: 8 weeks of made-up sessions for a made-up shopping app.

Two things are planted in weeks 5 to 8, so the SQL has something real to find:
  1. a campaign brings in many more new users, who buy less often
  2. Android version 5.2 has a broken "add to cart" button for some sessions
No company data is used anywhere.
"""
import random
import sqlite3

random.seed(11)
STEPS = ["store_page", "product_page", "cart", "order"]
# chance of moving to the next step: store > product > cart > order
RATES = {"existing": [0.62, 0.40, 0.52], "new": [0.50, 0.28, 0.34]}
BUG_FACTOR = 0.55  # product > cart rate on Android 5.2


def sessions():
    session_id = 0
    for week in range(1, 9):
        after = week >= 5
        for user_type, count in (("existing", 6000), ("new", 6500 if after else 2500)):
            for _ in range(count):
                session_id += 1
                platform = "Android" if random.random() < 0.7 else "iOS"
                updated = after and random.random() < 0.6
                version = "5.2" if updated else "5.1"
                rates = list(RATES[user_type])
                if platform == "Android" and version == "5.2":
                    rates[1] *= BUG_FACTOR
                reached = 1
                for rate in rates:
                    if random.random() >= rate:
                        break
                    reached += 1
                yield session_id, week, user_type, platform, version, reached


db = sqlite3.connect("funnel.db")
db.executescript("""
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS events;
CREATE TABLE sessions (session_id INTEGER PRIMARY KEY, week INTEGER, period TEXT,
                       user_type TEXT, platform TEXT, app_version TEXT);
CREATE TABLE events (session_id INTEGER, step TEXT);
""")
for sid, week, user_type, platform, version, reached in sessions():
    period = "after" if week >= 5 else "before"
    db.execute("INSERT INTO sessions VALUES (?,?,?,?,?,?)", (sid, week, period, user_type, platform, version))
    db.executemany("INSERT INTO events VALUES (?,?)", [(sid, step) for step in STEPS[:reached]])
db.execute("CREATE INDEX idx_events ON events (session_id, step)")
db.commit()
print("funnel.db ready:", db.execute("SELECT COUNT(*) FROM sessions").fetchone()[0], "sessions")
