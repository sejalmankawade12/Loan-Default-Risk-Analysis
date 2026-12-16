-- Create clean views first, then export on single lines
CREATE OR REPLACE VIEW vw_tableau_portfolio_overview AS
SELECT
    portfolio_segment,
    loan_status,
    issue_year,
    issue_month,
    grade,
    purpose,
    term,
    COUNT(*) AS loan_count,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amnt,
    ROUND(SUM(out_prncp), 2) AS total_out_prncp,
    ROUND(SUM(total_pymnt), 2) AS total_pymnt_received,
    ROUND(SUM(int_rate * funded_amnt) / NULLIF(SUM(funded_amnt), 0), 4) AS weighted_avg_int_rate
FROM loans
GROUP BY 1, 2, 3, 4, 5, 6, 7;

CREATE OR REPLACE VIEW vw_tableau_resolved_risk_cube AS
SELECT
    issue_year,
    grade,
    sub_grade,
    term,
    purpose,
    income_tier,
    dti_bucket,
    emp_length,
    home_ownership,
    verification_status,
    application_type,
    COUNT(*) AS resolved_loans,
    SUM(CASE WHEN is_default = 0 THEN 1 ELSE 0 END) AS fully_paid_loans,
    SUM(is_default) AS defaulted_loans,
    ROUND(SUM(funded_amnt), 2) AS funded_amnt,
    ROUND(SUM(int_rate * funded_amnt), 2) AS weighted_int_rate_num,
    ROUND(SUM(dti * funded_amnt), 2) AS weighted_dti_num,
    ROUND(SUM(fico_avg * funded_amnt), 2) AS weighted_fico_num,
    ROUND(SUM(total_pymnt), 2) AS total_pymnt,
    ROUND(SUM(total_rec_prncp), 2) AS total_rec_prncp,
    ROUND(SUM(total_rec_int), 2) AS total_rec_int,
    ROUND(SUM(net_recovery), 2) AS net_recovery,
    ROUND(SUM(principal_loss), 2) AS principal_loss,
    ROUND(SUM(net_profit_loss), 2) AS net_profit_loss
FROM loans
WHERE is_resolved = 1
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11;

CREATE OR REPLACE VIEW vw_tableau_state_risk_map AS
SELECT
    addr_state,
    grade,
    COUNT(*) AS resolved_loans,
    SUM(is_default) AS defaulted_loans,
    ROUND(SUM(funded_amnt), 2) AS funded_amnt,
    ROUND(SUM(principal_loss), 2) AS principal_loss,
    ROUND(SUM(net_profit_loss), 2) AS net_profit_loss
FROM loans
WHERE is_resolved = 1
GROUP BY 1, 2;

\copy (SELECT * FROM vw_tableau_portfolio_overview) TO 'tableau/data_extracts/01_portfolio_overview.csv' WITH CSV HEADER
\copy (SELECT * FROM vw_tableau_resolved_risk_cube) TO 'tableau/data_extracts/02_resolved_risk_cube.csv' WITH CSV HEADER
\copy (SELECT * FROM vw_tableau_state_risk_map) TO 'tableau/data_extracts/03_state_risk_map.csv' WITH CSV HEADER
