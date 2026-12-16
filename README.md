# Loan Default Risk & Credit Portfolio Analysis (2.26M Loans | $34.0B Book)

An end-to-end BFSI Credit Risk & Portfolio Analytics case study analyzing **2,260,668 LendingClub loans ($34.00B funded capital)** using **PostgreSQL 16**, **Python**, and **Tableau Public**.

🔗 **Interactive Tableau Public Workbook:** [View Live 4-Dashboard Suite on Tableau Public](https://public.tableau.com/app/profile/sejal.mankawade/viz/LoanDefaultRiskCreditPortfolioAnalysis/ExecutiveOverview)

---

## 1. Business Problem & Analytical Objectives
Unsecured consumer lending requires balancing aggressive origination growth against credit losses. High headline interest rates on subprime loans often mask negative net returns once post-charge-off principal write-offs and recovery costs are accounted for.

This project answers four core executive credit risk questions:
1. **Portfolio Health:** What is the true capital-at-risk split across resolved, active, and early-delinquency books?
2. **Default Drivers:** How strongly do credit grade, DTI (FOIR), income tier, housing status, and loan tenure (36 vs. 60 months) drive default probability?
3. **Pricing Adequacy:** Where does risk-based interest pricing fail to cover Loss Given Default (LGD)?
4. **Loss Concentration:** Which loan purposes and borrower segments generate the highest absolute dollar principal losses?

---

## 2. Architecture & Tech Stack
* **Database & SQL Analytics (`PostgreSQL 16`):** Memory-safe streaming ingestion of 2.26M records (`145` raw columns $\rightarrow$ `38` analytical features), strict anti-leakage separation of resolved vs. active loans, and 26 production SQL queries (CTEs, window functions, cohort seasoning, and multi-dimensional OLAP cubes).
* **Data Engineering & EDA (`Python` — `pandas`, `numpy`, `matplotlib`, `seaborn`):** Chunked data validation, outlier/null auditing, and statistical distribution analysis.
* **Executive BI Suite (`Tableau Public`):** 4 interactive widescreen (`1366 × 768`) dashboards built on pre-aggregated PostgreSQL analytical extracts (`01_portfolio_overview.csv`, `02_resolved_risk_cube.csv`, `03_state_risk_map.csv`).

---

## 3. Key Analytical Findings
* **Portfolio Scale:** `2,260,668` total loans issued totaling **$34.00B** in funded capital, with **$9.51B** in active principal remaining on the books.
* **Resolved Book Baseline:** Across **1,345,350 resolved loans**, cumulative default rate stands at **19.96%** (`268,559` defaults), generating **+$500.32M** net profit after **$2.73B** in unrecovered principal losses.
* **The Grade E–G Negative Yield Cliff:** Net yield on funded capital drops from **+5.34%** (Grade A) and **+5.11%** (Grade B) to **+0.10%** (Grade D), turning sharply negative in **Grade E (-1.84%)**, **Grade F (-4.61%)**, and **Grade G (-9.49%)**.
* **Leverage & Income Sensitivity:** Default rates double from **14.89%** (`DTI < 10%`) to **29.19%** (`DTI > 30%`), and drop from **23.62%** (`Income < $40k`) to **15.28%** (`Income > $120k`).
* **Loss Concentration:** `debt_consolidation` generates **64.1% ($1.75B)** of all principal write-offs due to volume, while `small_business` carries the highest segment default rate (**29.71%**).

---

## 4. Interactive Tableau Dashboards

### Dashboard 1: Executive Portfolio Overview
![Executive Portfolio Overview](images/dashboard_screenshots/01_executive_overview.png)

### Dashboard 2: Loan Default Risk Drivers
![Loan Default Risk Drivers](images/dashboard_screenshots/02_default_risk_drivers.png)

### Dashboard 3: Risk-Based Pricing & Yield Adequacy
![Risk-Based Pricing & Yield Adequacy](images/dashboard_screenshots/03_pricing_yield_adequacy.png)

### Dashboard 4: Portfolio Exposure & Loss Concentration
![Portfolio Exposure & Loss Concentration](images/dashboard_screenshots/04_exposure_loss_concentration.png)

---

## 5. Repository Structure
```text
Loan-Default-Risk-Analysis/
├── data/                        # Raw & cleaned dataset instructions (.gitignore protected)
├── sql/
│   ├── 01_schema_and_load.sql   # PostgreSQL DDL & streaming ETL setup
│   ├── 02_portfolio_eda.sql     # Portfolio segmentation, vintage & driver queries
│   ├── 03_pricing_and_loss.sql  # Net yield, LGD, and recovery economics
│   └── 04_tableau_extracts.sql  # Pre-aggregated BI extract generation
├── notebooks/                   # Python chunked auditing & statistical EDA
├── tableau/
│   └── data_extracts/           # Aggregated CSV extracts powering Tableau Public
├── images/
│   └── dashboard_screenshots/   # High-resolution exports of all 4 dashboards
├── reports/
│   └── credit_risk_report.md    # Executive Credit Risk & Underwriting Report
└── README.md