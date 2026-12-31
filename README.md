# Six business questions answered in SQL

*Personal portfolio project on public data. Not work for a client or employer.*

A year of sales from a UK online gift shop: 541,909 raw lines, about 9.8 million pounds. All the analysis is SQL. Python only loads the file and draws the chart.

**Short answer for the owner:** 10% of customers bring in 60% of the revenue. Only 1 in 5 new customers orders again the next month, but 62% come back within six months.

## The questions

| Question | Answer | SQL used |
| --- | --- | --- |
| [Is revenue growing?](sql/01_monthly_revenue.sql) | Strong autumn: from 0.7m in August to 1.4m in November | `LAG` |
| [Who brings in the money?](sql/02_customer_concentration.sql) | Top 10% of customers bring 60%, top 20% bring 74% | `NTILE`, running total |
| [Do new customers return?](sql/03_cohort_retention.sql) | 20% order again the next month | cohort join |
| [How long until a second order?](sql/04_second_order.sql) | 14% within 30 days, 41% within 90, 62% within 180 | `LEAD`, `ROW_NUMBER` |
| [Which good customers went quiet?](sql/05_win_back_list.sql) | 101 people who had spent 200,000 pounds | gap against each customer's own habit |
| [What sells together?](sql/06_bought_together.sql) | Matching tea sets: 73% of green tea plate orders also include the pink one | self-join, lift |

![Retention](figures/retention.png)

## Traps in the data

- **December 2010 looks far too loyal.** The file starts there, so its "new" customers are mostly existing ones (37% return next month, against 20% for truly new customers). That month is left out of the new-customer figures.
- **December 2011 is not a crash.** The file stops on 9 December.
- **Two huge orders were mistakes**, cancelled in full soon after. They are removed.
- **15% of revenue has no customer ID**, so customer figures do not cover it.
- Exact duplicate lines are removed. Some could be real repeat lines, so this is a judgement call.

All cleaning rules are in one file: [`sql/00_clean.sql`](sql/00_clean.sql). `run.py` stops if basic checks fail, for example if monthly revenue does not add up to the total.

## Run it

```bash
pip install -r requirements.txt
python run.py    # under a minute, creates shop.db (SQLite)
```

## Credits

Data: Chen (2015), [Online Retail](https://doi.org/10.24432/C5BW33), UCI, CC BY 4.0.
