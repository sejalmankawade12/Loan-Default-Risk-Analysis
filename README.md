# Loan Default Risk & Credit Portfolio Analysis

**Domain:** BFSI (Banking, Financial Services & Insurance)  
**Tools:** Python (Pandas, NumPy, Matplotlib, Seaborn), PostgreSQL, Excel, Power BI, Git & GitHub  
**Dataset:** [LendingClub Accepted Loans Dataset (2007–2018 Q4)](https://www.kaggle.com/datasets/wordsforthewise/lending-club)

---

## 1. Business Problem Statement

As a Data Analyst supporting the Credit Risk Management team at a retail lending institution offering unsecured personal loans, the objective of this project is to evaluate historical loan performance, uncover drivers of borrower default, and assess overall portfolio health. While many borrowers repay their obligations on time, defaults create direct principal write-offs and erode portfolio profitability. Management needs evidence-based insights into risk concentrations and pricing adequacy to refine underwriting policies and reduce future credit losses.

### Key Management Questions
1. **Portfolio Default Rate:** What percentage of borrowers default on their loans?
2. **High-Risk Segments:** Which borrower categories exhibit the highest default risk?
3. **Risk-Based Pricing Adequacy:** Does a higher interest rate indicate a riskier borrower, and does loan pricing adequately compensate for realised credit losses?
4. **Portfolio Exposure & Concentration:** Which loan grades and loan purposes contribute most to overall portfolio risk and financial loss?
5. **Actionable Strategy:** How can the institution improve lending decisions and reduce credit losses?

---

## 2. Analytical Methodology & Key Decisions

### Why `Current` Loans Are Excluded from Default Rate Calculations
Default rates are calculated strictly on **resolved loans** (`Fully Paid`, `Charged Off`, and `Default`), excluding active loans marked as `Current` or `In Grace Period`. Because `Current` loans are still mid-repayment and have not completed their full loan tenure, their final outcome is unknown—a statistical condition known as **right-censoring**. Including `Current` loans in the denominator artificially inflates the loan count without accounting for future defaults that have not yet occurred, which would significantly understate the true historical default rate. Active loans are therefore segmented and analysed separately for ongoing portfolio exposure.

$$\text{Default Rate (\%)} = \left( \frac{\text{Charged Off Loans} + \text{Default Loans}}{\text{Fully Paid Loans} + \text{Charged Off Loans} + \text{Default Loans}} \right) \times 100$$

### Additional Guardrails
* **Data Leakage Prevention:** Post-origination variables (such as `total_pymnt`, `recoveries`, and `last_pymnt_d`) are excluded from borrower risk profiling at origination and used exclusively for historical loss and recovery evaluation.
* **Default Rate vs. Portfolio Exposure:** Segments are evaluated both by their internal default rate (%) and their total share of funded capital and charged-off losses.
* **Indian BFSI Context Mapping:** Concepts are mapped to Indian retail banking equivalents for domain clarity (e.g., *DTI* $\rightarrow$ *FOIR*, *Charged Off* $\rightarrow$ *Written-off account*, *Loan Grades A–G* $\rightarrow$ *Internal credit risk ratings*).

---

## 3. Initial Analytical Hypotheses

Before inspecting the data, the following five hypotheses have been formulated for testing during Exploratory Data Analysis (EDA) and SQL analysis:

1. **Debt-to-Income Ratio (DTI):** Borrowers with higher DTI ratios (analogous to FOIR) carry tighter monthly cash-flow buffers and will exhibit higher default rates than low-DTI borrowers.
2. **Internal Credit Grades:** Default rates will increase monotonically from Grade A to Grade G, validating the internal risk-grading framework.
3. **Interest Rate & Loss Compensation:** Higher interest rates will correlate with higher default rates, though net yield after accounting for principal write-offs and low recoveries may reveal that certain high-risk grades are underpriced relative to realised losses.
4. **Loan Purpose Concentration:** High-volume loan purposes (such as debt consolidation and credit card refinancing) will drive the largest absolute rupee/dollar losses even if smaller categories (such as small business loans) exhibit higher percentage default rates.
5. **Income & Employment Stability:** Borrowers with higher verified annual incomes and longer employment tenures will demonstrate stronger repayment resilience and lower default rates.

---

## 4. Repository Structure

```text
Loan-Default-Risk-Analysis/
├── data/
│   ├── raw/                  # Raw dataset (excluded from Git)
│   └── processed/            # Cleaned & validated outputs (excluded from Git)
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   └── 03_exploratory_analysis.ipynb
├── sql/
│   ├── schema.sql
│   ├── data_exploration.sql
│   └── credit_risk_analysis.sql
├── powerbi/
│   └── credit_risk_dashboard.pbix
├── reports/
│   ├── business_requirement_document.pdf
│   ├── data_dictionary.pdf
│   └── credit_risk_report.pdf
├── images/
│   └── dashboard_screenshots/
├── README.md
└── requirements.txt