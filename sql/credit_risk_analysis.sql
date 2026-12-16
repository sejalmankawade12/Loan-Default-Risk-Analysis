-- ============================================================================
-- PROJECT: Loan Default Risk & Credit Portfolio Analysis
-- FILE:    sql/credit_risk_analysis.sql
-- DB:      PostgreSQL 16 (Database: lending_club, Table: loans)
-- PURPOSE: 26 Business-Oriented Analytical Queries Answering Management's 5 Qs
-- ============================================================================

-- ----------------------------------------------------------------------------
-- MODULE 1: EXECUTIVE PORTFOLIO OVERVIEW & DATA RECONCILIATION (Q1 - Q4)
-- ----------------------------------------------------------------------------

-- Q1: Full Portfolio Breakdown by Repayment Segment (Resolved vs. Unresolved)
SELECT
    portfolio_segment,
    COUNT(*) AS total_loans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS share_of_loans_pct,
    ROUND(SUM(funded_amnt) / 1e9, 3) AS funded_amount_bn,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_size,
    ROUND(AVG(int_rate), 2) AS avg_interest_rate_pct
FROM loans
GROUP BY portfolio_segment
ORDER BY total_loans DESC;

-- Q2: Baseline Resolved Portfolio KPI Summary (Management Question 1)
SELECT
    COUNT(*) AS resolved_loans,
    SUM(CASE WHEN is_default = 0 THEN 1 ELSE 0 END) AS fully_paid_loans,
    SUM(is_default) AS defaulted_loans,
    ROUND(AVG(is_default) * 100, 2) AS overall_default_rate_pct,
    ROUND(SUM(funded_amnt) / 1e9, 2) AS total_funded_bn,
    ROUND(SUM(total_pymnt) / 1e9, 2) AS total_collected_bn,
    ROUND(SUM(principal_loss) / 1e9, 2) AS total_principal_loss_bn,
    ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_portfolio_profit_mn
FROM loans
WHERE is_resolved = 1;

-- Q3: Active & Early-Delinquency Exposure at Risk (Unresolved Book Monitoring)
SELECT
    loan_status,
    COUNT(*) AS active_loans,
    ROUND(SUM(funded_amnt) / 1e6, 2) AS original_funded_mn,
    ROUND(SUM(out_prncp) / 1e6, 2) AS remaining_principal_at_risk_mn,
    ROUND(AVG(int_rate), 2) AS avg_interest_rate_pct,
    ROUND(AVG(dti), 2) AS avg_dti
FROM loans
WHERE portfolio_segment IN ('Active/Current', 'Early Delinquency')
GROUP BY loan_status
ORDER BY remaining_principal_at_risk_mn DESC;

-- Q4: Application Type Comparison (Individual vs. Joint Co-Borrower)
SELECT
    application_type,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amnt,
    ROUND(AVG(annual_inc), 2) AS avg_stated_income,
    ROUND(AVG(dti), 2) AS avg_dti,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans
WHERE is_resolved = 1
GROUP BY application_type
ORDER BY resolved_loans DESC;


-- ----------------------------------------------------------------------------
-- MODULE 2: CREDIT GRADE, SUB-GRADE & PRICING ADEQUACY (Q5 - Q9)
-- ----------------------------------------------------------------------------

-- Q5: Credit Grade Risk, Pricing & Realised Net Yield (Management Question 3)
SELECT
    grade,
    COUNT(*) AS resolved_loans,
    ROUND(SUM(funded_amnt) / 1e6, 2) AS funded_mn,
    ROUND(AVG(int_rate), 2) AS avg_interest_rate_pct,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn,
    ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_profit_loss_mn,
    ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_on_funded_pct
FROM loans
WHERE is_resolved = 1
GROUP BY grade
ORDER BY grade;

-- Q6: Granular Sub-Grade Break-Even Identification (Finding the Exact Yield Tipping Point)
WITH subgrade_metrics AS (
    SELECT
        grade,
        sub_grade,
        COUNT(*) AS resolved_loans,
        ROUND(AVG(int_rate), 2) AS avg_int_rate,
        ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
        ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_profit_mn,
        ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_pct
    FROM loans
    WHERE is_resolved = 1
    GROUP BY grade, sub_grade
)
SELECT
    *,
    CASE
        WHEN net_yield_pct >= 2.0 THEN 'Profitable Core'
        WHEN net_yield_pct >= 0.0 THEN 'Marginal / Break-Even'
        ELSE 'Value-Destructive (Underpriced)'
    END AS pricing_adequacy_tier
FROM subgrade_metrics
ORDER BY sub_grade;

-- Q7: Loan Tenure (36 vs. 60 Months) Interaction Across Credit Grades
SELECT
    grade,
    term AS tenure_months,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(int_rate), 2) AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_pct
FROM loans
WHERE is_resolved = 1
GROUP BY grade, term
ORDER BY grade, term;

-- Q8: Interest Rate Quartiles vs. Realised Default Rate & Loss Severity
WITH rate_bands AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY int_rate) AS rate_quartile
    FROM loans
    WHERE is_resolved = 1
)
SELECT
    rate_quartile,
    MIN(int_rate) AS min_rate,
    MAX(int_rate) AS max_rate,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_pct
FROM rate_bands
GROUP BY rate_quartile
ORDER BY rate_quartile;

-- Q9: Top 5 Worst Sub-Grades by Absolute Dollar Principal Loss (Window Ranking)
SELECT
    sub_grade,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn,
    ROUND(SUM(principal_loss) * 100.0 / SUM(SUM(principal_loss)) OVER (), 2) AS pct_of_all_losses,
    RANK() OVER (ORDER BY SUM(principal_loss) DESC) AS loss_rank
FROM loans
WHERE is_resolved = 1
GROUP BY sub_grade
ORDER BY loss_rank
LIMIT 5;


-- ----------------------------------------------------------------------------
-- MODULE 3: BORROWER FINANCIAL CAPACITY & STABILITY (Q10 - Q14)
-- ----------------------------------------------------------------------------

-- Q10: DTI (FOIR Equivalent) Risk Ladder (Management Question 2)
SELECT
    dti_bucket,
    COUNT(*) AS resolved_loans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS portfolio_share_pct,
    ROUND(AVG(int_rate), 2) AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn
FROM loans
WHERE is_resolved = 1 AND dti_bucket <> 'Unknown'
GROUP BY dti_bucket
ORDER BY MIN(dti);

-- Q11: Annual Income Tier Performance & Loan-to-Income (LTI) Burden
SELECT
    income_tier,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(annual_inc), 0) AS avg_annual_inc,
    ROUND(AVG(loan_amnt), 0) AS avg_loan_amnt,
    ROUND(AVG(loan_amnt / NULLIF(annual_inc, 0)) * 100, 2) AS avg_loan_to_income_pct,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans
WHERE is_resolved = 1 AND income_tier <> 'Unknown'
GROUP BY income_tier
ORDER BY MIN(annual_inc);

-- Q12: Income Verification Status Paradox (Adverse Selection Check)
SELECT
    verification_status,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amnt,
    ROUND(AVG(dti), 2) AS avg_dti,
    ROUND(AVG(int_rate), 2) AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans
WHERE is_resolved = 1
GROUP BY verification_status
ORDER BY default_rate_pct DESC;

-- Q13: Employment Length Stability Analysis
SELECT
    emp_length,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(annual_inc), 0) AS avg_income,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans
WHERE is_resolved = 1
GROUP BY emp_length, emp_length_years
ORDER BY emp_length_years NULLS LAST;

-- Q14: Home Ownership & Housing Stability Impact
SELECT
    home_ownership,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(annual_inc), 0) AS avg_income,
    ROUND(AVG(fico_avg), 1) AS avg_fico,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn
FROM loans
WHERE is_resolved = 1 AND home_ownership IN ('MORTGAGE', 'RENT', 'OWN')
GROUP BY home_ownership
ORDER BY default_rate_pct DESC;


-- ----------------------------------------------------------------------------
-- MODULE 4: CREDIT BUREAU & UTILISATION SIGNALS (Q15 - Q18)
-- ----------------------------------------------------------------------------

-- Q15: FICO Score Band Calibration (CIBIL Score Equivalent)
WITH fico_bands AS (
    SELECT
        *,
        CASE
            WHEN fico_avg < 670 THEN 'Fair (<670)'
            WHEN fico_avg BETWEEN 670 AND 699 THEN 'Good-Low (670-699)'
            WHEN fico_avg BETWEEN 700 AND 739 THEN 'Good-High (700-739)'
            ELSE 'Very Good / Prime (740+)'
        END AS fico_band
    FROM loans
    WHERE is_resolved = 1 AND fico_avg IS NOT NULL
)
SELECT
    fico_band,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(int_rate), 2) AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_pct
FROM fico_bands
GROUP BY fico_band
ORDER BY MIN(fico_avg);

-- Q16: Revolving Credit Utilisation Buckets (Credit Card Utilisation Equivalent)
WITH util_bands AS (
    SELECT
        *,
        CASE
            WHEN revol_util < 25 THEN '0-25% (Low)'
            WHEN revol_util < 50 THEN '25-50% (Moderate)'
            WHEN revol_util < 75 THEN '50-75% (High)'
            ELSE '75%+ (Maxed Out)'
        END AS util_bucket
    FROM loans
    WHERE is_resolved = 1 AND revol_util IS NOT NULL
)
SELECT
    util_bucket,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(AVG(int_rate), 2) AS avg_int_rate
FROM util_bands
GROUP BY util_bucket
ORDER BY MIN(revol_util);

-- Q17: Recent Credit Bureau Hard Inquiries (inq_last_6mths — Credit Hunger Signal)
SELECT
    CASE WHEN inq_last_6mths >= 3 THEN '3+ Inquiries' ELSE inq_last_6mths::TEXT END AS inquiries_6m,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(AVG(int_rate), 2) AS avg_int_rate
FROM loans
WHERE is_resolved = 1 AND inq_last_6mths IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- Q18: Prior Delinquencies (24M) & Public Bankruptcy Impact
SELECT
    CASE WHEN delinq_2yrs > 0 THEN '1+ Past Delinquency (24M)' ELSE 'Clean (0 Delinquencies)' END AS delinq_history,
    CASE WHEN pub_rec_bankruptcies > 0 THEN 'Prior Bankruptcy' ELSE 'No Bankruptcy' END AS bankruptcy_flag,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans
WHERE is_resolved = 1
GROUP BY 1, 2
ORDER BY default_rate_pct DESC;


-- ----------------------------------------------------------------------------
-- MODULE 5: LOAN PURPOSE & EXPOSURE CONCENTRATION (Q19 - Q21)
-- ----------------------------------------------------------------------------

-- Q19: Default Rate vs. Portfolio Loss Concentration by Purpose (Management Question 4)
SELECT
    purpose,
    COUNT(*) AS resolved_loans,
    ROUND(SUM(funded_amnt) / 1e6, 2) AS funded_mn,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn,
    ROUND(SUM(principal_loss) * 100.0 / SUM(SUM(principal_loss)) OVER (), 2) AS share_of_total_loss_pct,
    RANK() OVER (ORDER BY AVG(is_default) DESC) AS default_rate_rank,
    RANK() OVER (ORDER BY SUM(principal_loss) DESC) AS dollar_loss_rank
FROM loans
WHERE is_resolved = 1
GROUP BY purpose
ORDER BY principal_loss_mn DESC;

-- Q20: Debt Consolidation Deep-Dive Across Credit Grades (Where Does the $1.75B Loss Live?)
SELECT
    grade,
    COUNT(*) AS debt_consol_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn,
    ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_profit_loss_mn
FROM loans
WHERE is_resolved = 1 AND purpose = 'debt_consolidation'
GROUP BY grade
ORDER BY grade;

-- Q21: Top 10 US States by Funded Volume & Their Default Performance
SELECT
    addr_state,
    COUNT(*) AS resolved_loans,
    ROUND(SUM(funded_amnt) / 1e6, 2) AS funded_mn,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn
FROM loans
WHERE is_resolved = 1
GROUP BY addr_state
HAVING COUNT(*) >= 10000
ORDER BY funded_mn DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- MODULE 6: VINTAGE, TIME TRENDS & RECOVERY ECONOMICS (Q22 - Q26)
-- ----------------------------------------------------------------------------

-- Q22: Annual Origination Volume, Maturation Rate & Resolved Default Trend (2007-2018)
SELECT
    issue_year,
    COUNT(*) AS total_issued,
    SUM(is_resolved) AS resolved_loans,
    ROUND(SUM(is_resolved) * 100.0 / COUNT(*), 1) AS pct_matured,
    ROUND(AVG(CASE WHEN is_resolved = 1 THEN is_default END) * 100, 2) AS resolved_default_rate_pct,
    ROUND(AVG(int_rate), 2) AS avg_issued_int_rate
FROM loans
WHERE portfolio_segment <> 'Legacy Policy'
GROUP BY issue_year
ORDER BY issue_year;

-- Q23: Year-over-Year Change in Origination Volume & Default Rate (LAG Window Function)
WITH yearly_stats AS (
    SELECT
        issue_year,
        COUNT(*) AS resolved_loans,
        ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
    FROM loans
    WHERE is_resolved = 1
    GROUP BY issue_year
)
SELECT
    issue_year,
    resolved_loans,
    default_rate_pct,
    LAG(default_rate_pct) OVER (ORDER BY issue_year) AS prev_year_default_rate,
    ROUND(default_rate_pct - LAG(default_rate_pct) OVER (ORDER BY issue_year), 2) AS yoy_bps_change_pct
FROM yearly_stats
ORDER BY issue_year;

-- Q24: Post-Charge-Off Recovery Rate & Loss Given Default (LGD) by Grade
SELECT
    grade,
    COUNT(*) AS defaulted_loans,
    ROUND(SUM(funded_amnt) / 1e6, 2) AS defaulted_funded_mn,
    ROUND(SUM(total_rec_prncp) / 1e6, 2) AS principal_repaid_before_default_mn,
    ROUND(SUM(net_recovery) / 1e6, 2) AS post_chargeoff_net_recovery_mn,
    ROUND(SUM(principal_loss) / 1e6, 2) AS net_principal_loss_mn,
    ROUND(SUM(principal_loss) * 100.0 / SUM(funded_amnt), 2) AS loss_given_default_lgd_pct
FROM loans
WHERE is_resolved = 1 AND is_default = 1
GROUP BY grade
ORDER BY grade;

-- Q25: Compound High-Risk Segment Matrix (Grade x DTI x Tenure — Management Question 5)
SELECT
    grade,
    term AS tenure_months,
    dti_bucket,
    COUNT(*) AS resolved_loans,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_profit_loss_mn
FROM loans
WHERE is_resolved = 1
  AND dti_bucket <> 'Unknown'
GROUP BY grade, term, dti_bucket
HAVING COUNT(*) >= 5000
ORDER BY default_rate_pct DESC
LIMIT 12;

-- Q26: Underwriting Policy Simulation — What If We Capped Grades E–G & High-DTI 60M Loans?
WITH policy_flags AS (
    SELECT
        *,
        CASE
            WHEN grade IN ('E', 'F', 'G') THEN 1
            WHEN grade = 'D' AND term = 60 AND dti > 25 THEN 1
            ELSE 0
        END AS would_reject_flag
    FROM loans
    WHERE is_resolved = 1
)
SELECT
    CASE WHEN would_reject_flag = 1 THEN 'Proposed Tightened Reject Segment' ELSE 'Retained Core Portfolio' END AS policy_bucket,
    COUNT(*) AS resolved_loans,
    ROUND(SUM(funded_amnt) / 1e9, 2) AS funded_bn,
    ROUND(AVG(is_default) * 100, 2) AS default_rate_pct,
    ROUND(SUM(principal_loss) / 1e6, 2) AS principal_loss_mn,
    ROUND(SUM(net_profit_loss) / 1e6, 2) AS net_profit_loss_mn,
    ROUND(SUM(net_profit_loss) * 100.0 / SUM(funded_amnt), 2) AS net_yield_pct
FROM policy_flags
GROUP BY 1;