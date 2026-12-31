"""Load the raw file into SQLite and answer six business questions in SQL.

Run:  python run.py      (about 1 minute). Results go to results/, the database to shop.db.
"""
import json, pathlib, sqlite3
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd


def build(con):
    d = pd.read_csv("data/online_retail.csv.gz", encoding="latin1", dtype=str, keep_default_na=False)
    d.columns = ["invoice", "stock_code", "description", "quantity", "invoice_ts", "unit_price", "customer_id", "country"]
    d["invoice_ts"] = pd.to_datetime(d.invoice_ts, format="%m/%d/%Y %H:%M").dt.strftime("%Y-%m-%d %H:%M")
    d.to_sql("raw_sales", con, if_exists="replace", index=False)
    con.executescript(pathlib.Path("sql/00_clean.sql").read_text())


def checks(con):
    """Numbers that must hold. If one breaks, the script stops."""
    q = lambda s: con.execute(s).fetchone()[0]
    assert q("SELECT COUNT(*) FROM sales WHERE unit_price <= 0 OR revenue IS NULL") == 0
    assert q("SELECT COUNT(*) FROM sales WHERE stock_code IN ('POST','DOT','M','BANK CHARGES')") == 0
    a, b = q("SELECT SUM(revenue) FROM sales"), q("SELECT SUM(r) FROM (SELECT SUM(revenue) r FROM sales GROUP BY month)")
    assert abs(a - b) < 1
    return {"raw_rows": q("SELECT COUNT(*) FROM raw_sales"), "clean_rows": q("SELECT COUNT(*) FROM sales"), "net_revenue": a,
            "customers": q("SELECT COUNT(DISTINCT customer_id) FROM sales"), "mistaken_orders_removed": q("SELECT COUNT(*) FROM mistakes"),
            "revenue_without_customer_id_pct": 100 * q("SELECT SUM(revenue) FROM sales WHERE customer_id IS NULL") / a,
            "returns_pct_of_gross": -100 * q("SELECT SUM(revenue) FROM sales WHERE quantity < 0") / q("SELECT SUM(revenue) FROM sales WHERE quantity > 0")}


def main():
    con = sqlite3.connect("shop.db"); build(con); R = {"checks": checks(con)}
    out = pathlib.Path("results"); out.mkdir(exist_ok=True); t = {}
    for f in sorted(pathlib.Path("sql").glob("0[1-6]*.sql")):
        t[f.stem[:2]] = d = pd.read_sql(f.read_text(), con); d.to_csv(out / f"{f.stem}.csv", index=False)
    w = t["05"]; R["win_back"] = {"customers": len(w), "past_spend": float(w.spend.sum()), "share_of_revenue_pct": float(100 * w.spend.sum() / R["checks"]["net_revenue"])}
    c = t["03"]
    R["retention"] = {"back_next_month_pct_" + k: float(100 * c[(c.months_later == 1) & m].active.sum() / c[(c.months_later == 0) & m].active.sum())
                      for k, m in {"new_2011": (c.cohort > "2010-12") & (c.cohort < "2011-11"), "dec_2010_mostly_existing": c.cohort == "2010-12"}.items()}
    R["concentration"] = t["02"].to_dict("records"); R["second_order"] = t["04"].iloc[0].to_dict()
    json.dump(R, open("results.json", "w"), indent=2, default=float); print(json.dumps(R, indent=1, default=float))
    for k in ("01", "03", "05", "06"): print(t[k].head(14).to_string())

    plt.rcParams.update({"font.size": 10, "figure.dpi": 150})
    p = c[c.months_later > 0].pivot(index="cohort", columns="months_later", values="retained_pct"); p = p[p.index < "2011-12"]
    fig, ax = plt.subplots(figsize=(8.5, 4.8)); im = ax.imshow(p, cmap="Blues", vmin=0, vmax=50, aspect="auto")
    for i in range(p.shape[0]):
        for j in range(p.shape[1]):
            v = p.iloc[i, j]
            if v == v: ax.text(j, i, f"{v:.0f}", ha="center", va="center", color="white" if v > 28 else "#1e293b")
    ax.set_xticks(range(p.shape[1]), p.columns); ax.set_yticks(range(p.shape[0]), p.index)
    ax.set(xlabel="Months after first order", ylabel="Month of first order", title="Customers who came back (%)"); fig.tight_layout(); fig.savefig("figures/retention.png"); plt.close(fig)


if __name__ == "__main__":
    main()
