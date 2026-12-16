-- sql/schema.sql
-- Database: lending_club
-- Target Table: loans (Cleaned 2007-2018 Q4 LendingClub Portfolio)

DROP TABLE IF EXISTS loans CASCADE;

CREATE TABLE loans (
    -- 1. Identifiers & Time Anchors
    id                      BIGINT PRIMARY KEY,
    issue_d                 DATE NOT NULL,
    issue_year              SMALLINT NOT NULL,
    issue_month             SMALLINT NOT NULL,
    earliest_cr_line        DATE,
    credit_history_years    NUMERIC(5,2),

    -- 2. Loan Terms & Pricing (Origination)
    loan_amnt               NUMERIC(12,2) NOT NULL,
    funded_amnt             NUMERIC(12,2) NOT NULL,
    term                    SMALLINT NOT NULL,
    int_rate                NUMERIC(6,3) NOT NULL,
    installment             NUMERIC(10,2) NOT NULL,
    grade                   VARCHAR(2) NOT NULL,
    sub_grade               VARCHAR(4) NOT NULL,

    -- 3. Borrower Profile (Origination)
    annual_inc              NUMERIC(14,2),
    income_tier             VARCHAR(25),
    emp_length              VARCHAR(20),
    emp_length_years        NUMERIC(4,1),
    home_ownership          VARCHAR(20),
    verification_status     VARCHAR(25),
    purpose                 VARCHAR(35),
    addr_state              VARCHAR(5),
    application_type        VARCHAR(20),

    -- 4. Credit Bureau Profile (Origination)
    dti                     NUMERIC(8,2),
    dti_bucket              VARCHAR(25),
    fico_range_low          SMALLINT,
    fico_range_high         SMALLINT,
    fico_avg                NUMERIC(5,1),
    open_acc                SMALLINT,
    total_acc               SMALLINT,
    revol_bal               NUMERIC(14,2),
    revol_util              NUMERIC(6,2),
    delinq_2yrs             SMALLINT,
    inq_last_6mths          SMALLINT,
    pub_rec                 SMALLINT,
    pub_rec_bankruptcies    SMALLINT,

    -- 5. Post-Origination Performance & Engineered Outcomes
    loan_status             VARCHAR(60) NOT NULL,
    portfolio_segment       VARCHAR(25) NOT NULL, -- 'Resolved', 'Active/Current', 'Early Delinquency', 'Legacy Policy'
    is_resolved             SMALLINT NOT NULL,    -- 1 if Fully Paid / Charged Off / Default (Standard Policy), else 0
    is_default              SMALLINT,             -- 1 if Charged Off/Default, 0 if Fully Paid, NULL if unresolved
    out_prncp               NUMERIC(12,2),
    total_pymnt             NUMERIC(12,2),
    total_rec_prncp         NUMERIC(12,2),
    total_rec_int           NUMERIC(12,2),
    recoveries              NUMERIC(12,2),
    collection_recovery_fee NUMERIC(12,2),
    last_pymnt_d            DATE,
    last_pymnt_amnt         NUMERIC(12,2),
    net_recovery            NUMERIC(12,2),
    principal_loss          NUMERIC(12,2),
    net_profit_loss         NUMERIC(12,2)
);

-- Indexes for fast analytical queries & Power BI slicing
CREATE INDEX idx_loans_is_resolved ON loans(is_resolved);
CREATE INDEX idx_loans_grade ON loans(grade, sub_grade);
CREATE INDEX idx_loans_issue_year ON loans(issue_year);
CREATE INDEX idx_loans_purpose ON loans(purpose);
CREATE INDEX idx_loans_segment ON loans(portfolio_segment);