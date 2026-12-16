"""Load the UCI diabetes file into SQLite, run sql/readmission_analysis.sql,
and build the cohort business case. Writes everything to outputs/.

Run from anywhere:  python3 -I scripts/run_analysis.py
Needs only Python 3 and pandas.
"""
import json
import re
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "diabetic_data.csv"
SQL = ROOT / "sql" / "readmission_analysis.sql"
OUT = ROOT / "outputs"

# ---------------------------------------------------------------------------
# Business case assumptions (change here; everything downstream recalculates)
# ---------------------------------------------------------------------------
ASSUMPTIONS = {
    # The dataset holds 10 years (1999-2008) of encounters from 130 hospitals and
    # has no dates, so annual figures assume an even spread across the 10 years.
    "years_in_data": 10,
    # Average cost of one readmission (the original analysis used $15K; AHRQ's
    # HCUP reports an all-payer average near this figure).
    "cost_per_readmission": 15_000,
    # Share of each cohort's readmissions the program prevents.
    "reduction_low": 0.15,
    "reduction_base": 0.25,
    # Program cost per enrolled discharge (care transitions call, pharmacist
    # medication review and a 7-day follow-up visit). An assumption, not data.
    "program_cost_per_discharge": 250,
}


def load(conn):
    df = pd.read_csv(DATA, dtype=str, keep_default_na=False)
    assert len(df) == 101_766, f"expected 101,766 rows, got {len(df):,}"
    df.to_sql("diabetic_raw", conn, index=False)


def run_sql(conn):
    text = SQL.read_text()
    first = text.index("-- [q_")
    conn.executescript(text[:first])  # staging table
    results = {}
    for m in re.finditer(r"-- \[(q_\w+)\][^\n]*\n", text):
        name = m.group(1)
        body = text[m.end():]
        stmt = body[: body.index(";") + 1]
        if name in results:
            continue
        results[name] = pd.read_sql_query(stmt, conn)
    return results


def business_case(cohorts):
    a = ASSUMPTIONS
    rows = []
    for _, r in cohorts.iterrows():
        enc_yr = r.encounters / a["years_in_data"]
        readm_yr = r.readmissions / a["years_in_data"]
        for label, red in (("low", a["reduction_low"]), ("base", a["reduction_base"])):
            prevented = readm_yr * red
            savings = prevented * a["cost_per_readmission"]
            cost = enc_yr * a["program_cost_per_discharge"]
            rows.append({
                "cohort": r.cohort, "scenario": label, "reduction": red,
                "encounters_per_year": enc_yr, "readmissions_per_year": readm_yr,
                "prevented_per_year": prevented, "gross_savings": savings,
                "program_cost": cost, "net_savings": savings - cost,
                "roi_pct": 100 * (savings - cost) / cost,
                "breakeven_cost_per_discharge": savings / enc_yr,
            })
    bc = pd.DataFrame(rows)
    tot = (bc.groupby("scenario", as_index=False)
             [["encounters_per_year", "readmissions_per_year", "prevented_per_year",
               "gross_savings", "program_cost", "net_savings"]].sum())
    tot["cohort"] = "TOTAL (3 cohorts)"
    tot["reduction"] = tot.scenario.map({"low": a["reduction_low"], "base": a["reduction_base"]})
    tot["roi_pct"] = 100 * tot.net_savings / tot.program_cost
    tot["breakeven_cost_per_discharge"] = tot.gross_savings / tot.encounters_per_year
    return pd.concat([bc, tot[bc.columns]], ignore_index=True)


def main():
    OUT.mkdir(exist_ok=True)
    conn = sqlite3.connect(":memory:")
    load(conn)
    res = run_sql(conn)
    for name, df in res.items():
        df.to_csv(OUT / f"{name[2:]}.csv", index=False)

    bc = business_case(res["q_cohorts"])
    bc.round(2).to_csv(OUT / "business_case.csv", index=False)

    h = res["q_headline"].iloc[0]
    a1c = res["q_a1c_tested"].set_index("segment")
    adm = res["q_admission_type"].set_index("segment")
    age = res["q_age"].set_index("segment")
    com = res["q_comorbidity"].set_index("segment")
    base = bc[(bc.scenario == "base") & (bc.cohort == "TOTAL (3 cohorts)")].iloc[0]
    low = bc[(bc.scenario == "low") & (bc.cohort == "TOTAL (3 cohorts)")].iloc[0]
    c = ASSUMPTIONS["cost_per_readmission"]
    metrics = {
        "encounters": int(h.encounters), "patients": int(h.patients),
        "readmissions_30d": int(h.readmissions_30d), "readmit_rate_pct": float(h.readmit_rate_pct),
        "eligible_rate_pct_excl_death_hospice": float(h.eligible_rate_pct),
        "total_cost_10yr": int(h.readmissions_30d) * c,
        "cost_per_year": int(h.readmissions_30d) * c / ASSUMPTIONS["years_in_data"],
        "no_a1c_pct_of_encounters": float(a1c.loc["Not tested", "pct_of_encounters"]),
        "no_a1c_rate_pct": float(a1c.loc["Not tested", "readmit_rate_pct"]),
        "no_a1c_pct_of_readmissions": float(a1c.loc["Not tested", "pct_of_readmissions"]),
        "a1c_tested_rate_pct": float(a1c.loc["Tested", "readmit_rate_pct"]),
        "emergency_rate_pct": float(adm.loc["Emergency", "readmit_rate_pct"]),
        "emergency_pct_of_readmissions": float(adm.loc["Emergency", "pct_of_readmissions"]),
        "age_20_30_rate_pct": float(age.loc["[20-30)", "readmit_rate_pct"]),
        "age_20_30_encounters": int(age.loc["[20-30)", "encounters"]),
        "age_20_30_readmissions": int(age.loc["[20-30)", "readmissions"]),
        "comorbid_2plus_rate_pct": float(com.loc["2+ groups", "readmit_rate_pct"]),
        "business_case_base": {k: round(float(base[k]), 1) for k in
                               ["encounters_per_year", "prevented_per_year", "gross_savings",
                                "program_cost", "net_savings", "roi_pct",
                                "breakeven_cost_per_discharge"]},
        "business_case_low": {k: round(float(low[k]), 1) for k in
                              ["prevented_per_year", "gross_savings", "net_savings", "roi_pct"]},
        "assumptions": ASSUMPTIONS,
    }
    (OUT / "metrics.json").write_text(json.dumps(metrics, indent=2))

    pd.set_option("display.width", 200)
    for name, df in res.items():
        print(f"\n== {name} ==\n{df.to_string(index=False)}")
    print("\n== business_case ==")
    print(bc.round(1).to_string(index=False))
    print("\n== metrics ==\n" + json.dumps(metrics, indent=2))


if __name__ == "__main__":
    main()
