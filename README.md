# Store funnel analysis

Conversion in a shopping app fell from 10.8% to 7.1%. This project works out why, using SQL.

The data is made up. Two problems were planted in it on purpose, to test whether the SQL finds them. No company data is used.

## Answer

About half of the fall is not a product problem.

| Cause | Effect on conversion | What to do |
|---|---|---|
| A campaign brought in many more new users, who buy less often | -1.8 points | Judge the campaign on its own numbers |
| "Add to cart" got much worse on Android version 5.2 | -1.9 points | Fix it first. It cost about 930 orders in 4 weeks |

On Android, 40.9% of existing users who opened a product added it to the cart on version 5.1. On version 5.2 it was 21.2%. iOS did not change much between the same two versions (38.5% and 40.8%), so the update itself is only a problem on Android.

## How it was found

| Query | Question |
|---|---|
| [01_what_happened](sql/01_what_happened.sql) | Did conversion fall, and in which week? |
| [02_which_step](sql/02_which_step.sql) | Which step got worse? |
| [03_mix_or_rate](sql/03_mix_or_rate.sql) | Different users, or worse conversion? |
| [04_who_is_affected](sql/04_who_is_affected.sql) | Which platform and version? |
| [05_orders_lost](sql/05_orders_lost.sql) | How many orders did it cost? |

Query 03 is the one that changes the decision. Query 02 shows every step getting worse, which looks like the whole app broke. Part of that is only the new users.

## Run it

You need Python 3. There is nothing to install.

```
python make_data.py
python run.py
```

The data is the same on every run, so you should get the numbers above.

## Limits

- The data is simulated and cleaner than real event data.
- The 930 lost orders assume that users on 5.2 would have bought at the same rate as users on 5.1.
- The split in query 03 looks at user type only. The order of the calculation moves a little of the effect between mix and rate.

Built with Claude.
