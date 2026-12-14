# poland-career-start-index
Analiza opłacalności startu kariery w polskich miastach (SQL + Power BI). 
# Poland Career Start Index (2020–2025)

An end-to-end data analytics project (**SQLite + Power BI**) evaluating the best Polish voivodeship capitals for starting a career. The project combines official macroeconomic and housing data (GUS) into a custom **0–100 composite index** comparing 16 major cities across 6 years (2020–2025).

---

## Business Objective

Young professionals and university graduates choosing a city to launch their career rarely make decisions based on salaries alone. High wages in top metropolises are often offset by steep housing costs, while cheaper cities can suffer from weaker job markets.

This project answers a practical question: **Which Polish regional capitals offer the best balance of wages, housing affordability, and labor market stability — and how has that balance shifted between 2020 and 2025?**

---

## Dashboard Preview

### Page 1: City Ranking & Overview (2025)
![Ranking and Overview](images/dashboard_page1_ranking.png)

### Page 2: 5-Year Trends & Housing Affordability (2020–2025)
![Trends 2020-2025](images/dashboard_page2_trends.png)

---

## Key Business Insights

1. **Katowice leads in a league of its own:** Although the TOP 3 remained highly consistent across the 6-year period (Katowice, Warsaw, and Poznań), **Katowice (`79.42 pts` in 2025)** consistently outperformed the runner-up by **10–20 points** year over year (`+15.0 pts` ahead of Warsaw at `64.42` in 2025). It is the only city combining strong wages, near-minimal unemployment, and relatively affordable housing.
2. **Bydgoszcz is the biggest rising star:** While still categorized as a *Solid Choice*, **Bydgoszcz** recorded the largest 5-year gain in the country (**`+11.15 pts`**, rising from `44.95` to `56.10`), driven by steady annual wage growth while maintaining accessible housing prices.
3. **Wrocław saw the sharpest decline:** **Wrocław** dropped the most over the 5-year window (**`-6.92 pts`**, from `58.36` to `51.44`), primarily due to rapid housing price appreciation outpacing local wage growth relative to peer cities.
4. **Purchasing power dipped in 2022, then rebounded:** Across all 16 capitals, average housing purchasing power bottomed out in **2022 (`11.16 m²` per annual gross salary)** before rebounding to **`11.59 m²` in 2025**. Over the full 2020–2025 window, average gross wages grew slightly faster in percentage terms (`+71.0%`, `+4,118 PLN`) than median housing prices (`+67.8%`, `+4,240 PLN/m²`). However, because this metric uses gross pay rather than take-home income and excludes mortgage financing costs, real-world affordability for entry-level buyers remains challenging.
5. **Clear regional divide:** The bottom tier (*Wymagający rynek* / Challenging Market, `< 45 pts`) is concentrated in Eastern Poland capitals (**Białystok `29.58`**, **Lublin `36.06`**, **Rzeszów `43.43`**) alongside **Kielce (`32.81`)** and **Łódź (`38.97`)**, where lower housing prices do not compensate for lower wages and higher unemployment.

---

## Methodology

* **Scope:** 16 Polish voivodeship capitals, annual data for **2020–2025** (`96` city-year observations).
* **Normalization (Min–Max, 0–100 scale):** Computed per year using SQL window functions (`OVER (PARTITION BY rok)`) so each city is benchmarked against peers within the same year without inflation distortion:
  * **Stimulant** *(higher is better)* — Average Gross Wage: $\frac{x - \min}{\max - \min} \times 100$
  * **Destimulants** *(lower is better)* — Median Price per m² & Unemployment Rate: $\frac{\max - x}{\max - \min} \times 100$
* **Weighted Composite Score:**
  * **40%** Gross Wage (`wynagrodzenie_brutto`)
  * **35%** Housing Cost (`mediana_ceny_m2`)
  * **25%** Unemployment Rate (`stopa_bezrobocia`)
* **City Tiers:**
  * **Lider startu** *(Career Start Leader)*: `≥ 60 pts`
  * **Solidny wybór** *(Solid Choice)*: `45 – 59.99 pts`
  * **Wymagający rynek** *(Challenging Market)*: `< 45 pts`

---

## Tech Stack & Architecture

* **SQLite (DB Browser for SQLite):** Relational schema design (`miasta`, `wynagrodzenia`, `bezrobocie`, `ceny_mieszkan`), exploratory analysis (YoY housing price changes with `LAG()`), multi-step CTE pipeline, Min–Max normalization, ranking (`RANK()`), categorization (`CASE WHEN`), and analytical view (`vw_career_start_index`).
* **Power BI Desktop:** Power Query data typing (preserving leading zeros in TERYT codes, handling `.` vs `,` locale conversion), DAX measures (`AVERAGE`, `CALCULATE`, `COUNTROWS`, 5-year delta calculations), and a two-page interactive dashboard.

### Repository Structure
```text
poland-career-start-index/
├── data_clean/
│   └── career_start_index.csv          # Exported analytical view for Power BI
├── images/
│   ├── dashboard_page1_ranking.png     # Page 1 screenshot
│   └── dashboard_page2_trends.png      # Page 2 screenshot
├── powerbi/
│   └── poland_career_start_index.pbix  # Interactive Power BI report
├── sql/
│   ├── 01_create_tables.sql                   # Database tables & schema setup
│   ├── 02_data_quality_checks.sql              # Data quality & validation queries
│   ├── 03_exploratory_analysis.sql     # Purchasing power & YoY price growth (LAG)
│   └── 04_career_start_index.sql       # Min-Max normalization, CTEs & analytical VIEW
└── README.md

---

## Limitations & Next Steps

To keep the analysis transparent, the current model has several known limitations that define the roadmap for v2.0:

* **Average vs. median wages:** Official city-level wage figures use the arithmetic mean, which can be pulled upward by high-earning outliers (e.g., senior IT/finance roles in Warsaw or Kraków). Incorporating **median wages** would better reflect typical entry-level earnings.
* **Gross vs. net income:** Calculations rely on gross wages, omitting tax thresholds and social security contributions that determine actual disposable income.
* **Buying vs. renting & mortgage costs:** Most graduates rent rather than buy property right after university, and eventual buyers rely on mortgages. Adding **median rental prices** and **average mortgage interest rates** would make the index even closer to real-world financial decisions.
* **Broader quality-of-life factors:** Future iterations could integrate public transit quality, air quality, or job offer volume per capita.
