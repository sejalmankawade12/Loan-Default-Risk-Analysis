# Executive Credit Risk & Portfolio Performance Report
**Portfolio:** US Unsecured Consumer & Small Business Lending Book (2007–2018 Originations)  
**Scope:** 2,260,668 Total Loans ($34.00B Funded Capital) | 1,345,350 Resolved Loans Evaluated  

---

## 1. Executive Summary
An end-to-end risk, pricing, and loss-severity audit of **2,260,668 originated loans** totaling **$34.00B** reveals a structurally profitable core prime book (`Grades A–C`) offset by severe value destruction in deep subprime tiers (`Grades E–G`) and concentrated principal losses in debt consolidation.

* **Portfolio Scale & Exposure:** Of the $34.00B funded book, **$9.51B** remains active principal at risk (`878,317` current loans and `34,252` early-delinquency loans).
* **Resolved Book Performance:** Across **1,345,350 resolved loans** (`Fully Paid` or `Charged Off`), the portfolio recorded a **19.96% cumulative default rate** (`268,559` defaults), generating **$500.32M in net cumulative profit** after absorbing **$2.73B in net unrecovered principal write-offs**.
* **The Negative Yield Cliff:** Risk-based interest rate pricing fails to compensate for Loss Given Default (LGD) beyond Grade D. While Grades A–C generate **+2.47% to +5.34%** net yield on funded capital, Grades E, F, and G produce negative net yields of **-1.84%**, **-4.61%**, and **-9.49%**, respectively.
* **Primary Loss Driver:** `debt_consolidation` accounts for **64.1% ($1.75B)** of all resolved principal losses due to sheer origination volume, whereas `small_business` exhibits the highest segment default frequency (**29.71%**).

---

## 2. Key Risk & Pricing Findings

### A. Credit Grade & Pricing Adequacy (The Grade E–G Cliff)
| Credit Grade | Default Rate (%) | Net Yield on Funded (%) | Economic Assessment |
| :--- | :---: | :---: | :--- |
| **Grade A** | 6.04% | +5.34% | Core profit engine; low default & high principal recovery |
| **Grade B** | 13.39% | +5.11% | Optimal risk-adjusted return at scale |
| **Grade C** | 22.44% | +2.47% | Profitable, requires DTI/tenure guardrails |
| **Grade D** | 30.39% | +0.10% | Marginal break-even threshold |
| **Grade E** | 38.48% | -1.84% | Value-destructive; interest margin absorbed by write-offs |
| **Grade F** | 45.20% | -4.61% | Severe capital erosion |
| **Grade G** | 49.93% | -9.49% | Near-50% default rate; unsustainable unit economics |

### B. Borrower Leverage, Income & Tenure Drivers
* **Debt-to-Income (DTI / FOIR) Monotonicity:** Default rates nearly double from **14.89%** in low-leverage borrowers (`DTI < 10%`) to **29.19%** in highly leveraged borrowers (`DTI > 30%`). Combining high DTI (`>30%`) with subprime grades (`F–G`) pushes default rates above **54%–57%**.
* **Income Resilience:** Default rates decline steadily across income tiers, falling from **23.62%** (`< $40k`) to **20.95%** (`$40k–$75k`), **17.71%** (`$75k–$120k`), and **15.28%** (`> $120k`).
* **Housing Stability:** Renters default at **23.22%** compared to **20.62%** for outright owners and **17.21%** for mortgage holders.
* **Loan Tenure Extension Risk:** Extending loan maturity from **36 months to 60 months** substantially elevates cumulative default exposure across every credit grade, compounding borrower payment fatigue and macroeconomic exposure.

### C. Loss Concentration & Vintage Maturation
* **Purpose Concentration:** `debt_consolidation` drives **$1.75B** in principal losses despite a moderate default rate (~21%), making it the primary dollar-loss lever. Conversely, `small_business` loans default at **29.71%** on smaller total exposure.
* **Right-Censoring on Recent Vintages:** Apparent default rate declines in **2017–2018** originations reflect incomplete loan seasoning (right-censoring) rather than improved credit quality, as 36- and 60-month loans from those vintages remained active at snapshot date.

---

## 3. Actionable Underwriting & Portfolio Recommendations

1. **Halt or Re-Price Grade E–G Originations (Projected Impact: Eliminates Negative-Yield Drag):**
   * Suspend direct originations in Grades F and G (`-4.61%` and `-9.49%` net yield) and restrict Grade E (`-1.84%`) exclusively to borrowers with verified income `> $75k` and `DTI < 20%`.
2. **Enforce Hard DTI × Grade Policy Caps:**
   * Cap maximum allowable DTI at **25%** for Grade D and **20%** for Grade E, eliminating the **45%–58%** default cells identified in the Grade × DTI risk matrix.
3. **Restrict 60-Month Tenure on Subprime & High-DTI Debt Consolidation:**
   * Limit 60-month loan terms to `Grades A–C` with `DTI < 25%` and require direct creditor disbursement for `debt_consolidation` loans above **$20,000** to prevent secondary credit card re-accumulation ("loan stacking").
4. **Apply Tighter Debt-Service Coverage on `small_business` Loans:**
   * Require minimum 24 months of documented cash-flow verification and restrict maximum ticket sizes on `small_business` applicants to curb the **29.71%** segment default rate.
5. **Track Vintage Performance via Cohort Seasoning Curves (MOB):**
   * Replace aggregate snapshot default rates with **Months-on-Book (MOB)** vintage loss curves (6, 12, 18, and 24-month charge-off rates) so risk teams evaluate 2017–2018 cohorts without right-censoring distortion.