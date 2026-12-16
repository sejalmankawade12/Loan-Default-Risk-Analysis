# Data Dictionary: LendingClub Credit Risk & Portfolio Analysis

**Source Dataset:** `accepted_2007_to_2018Q4.csv.gz` (2,260,701 raw rows $\rightarrow$ 2,260,668 valid loan records after removing 33 summary footer rows)  
**Curated Schema:** 37 Columns (28 Origination-Time Features + 9 Post-Origination Performance Fields)

---

## 1. Identifiers & Origination Time Anchors (3 Columns)

| Column Name | Data Type | Timing | Description | Indian BFSI Equivalent |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | Origination | Unique LendingClub loan listing identifier (Primary Key). | Loan Account Number / LAN |
| `issue_d` | `DATE` | Origination | Month and year the loan was funded (parsed to first of month). | Disbursement Date / Vintage |
| `earliest_cr_line` | `DATE` | Origination | Month the borrower's earliest reported credit line was opened. | Credit Bureau Vintage (CIBIL Age) |

---

## 2. Origination: Loan Terms & Pricing (7 Columns)

| Column Name | Data Type | Timing | Description | Indian BFSI Equivalent |
| :--- | :--- | :--- | :--- | :--- |
| `loan_amnt` | `NUMERIC(12,2)` | Origination | Listed amount of the loan applied for by the borrower ($). | Sanctioned Loan Amount |
| `funded_amnt` | `NUMERIC(12,2)` | Origination | Total amount committed to that loan at that point in time ($). | Disbursed Principal Amount |
| `term` | `SMALLINT` | Origination | Number of payments on the loan (`36` or `60` months). | Loan Tenure (Months) |
| `int_rate` | `NUMERIC(6,3)` | Origination | Annual interest rate on the loan (%). | Rate of Interest (ROI %) |
| `installment` | `NUMERIC(10,2)` | Origination | Monthly payment owed by the borrower ($). | Equated Monthly Installment (EMI) |
| `grade` | `VARCHAR(2)` | Origination | LendingClub assigned loan grade (`A` lowest risk to `G` highest risk). | Internal Credit Risk Rating |
| `sub_grade` | `VARCHAR(4)` | Origination | LendingClub assigned granular sub-grade (`A1` through `G5`). | Sub-rating / Risk Band |

---

## 3. Origination: Borrower Demographics & Capacity (7 Columns)

| Column Name | Data Type | Timing | Description | Indian BFSI Equivalent |
| :--- | :--- | :--- | :--- | :--- |
| `annual_inc` | `NUMERIC(14,2)` | Origination | Self-reported annual income provided by the borrower ($). | Gross Annual Income |
| `emp_length` | `VARCHAR(20)` | Origination | Employment length in years (`< 1 year` to `10+ years`). | Work Experience / Job Vintage |
| `home_ownership` | `VARCHAR(20)` | Origination | Home ownership status (`RENT`, `OWN`, `MORTGAGE`, `OTHER`). | Residence Ownership Type |
| `verification_status` | `VARCHAR(25)` | Origination | Indicates if income was verified by LendingClub (`Verified`, `Source Verified`, `Not Verified`). | Income / KYC Verification Status |
| `purpose` | `VARCHAR(30)` | Origination | Category provided by borrower for loan request (e.g., `debt_consolidation`, `credit_card`). | End-Use of Funds |
| `addr_state` | `VARCHAR(5)` | Origination | Two-letter US state code provided by the borrower. | State / Geographic Region |
| `application_type` | `VARCHAR(20)` | Origination | Indicates whether loan is an `Individual` or `Joint App` (co-borrower) application. | Sole vs. Co-Applicant Loan |

---

## 4. Origination: Credit Bureau Profile (11 Columns)

| Column Name | Data Type | Timing | Description | Indian BFSI Equivalent |
| :--- | :--- | :--- | :--- | :--- |
| `dti` | `NUMERIC(8,2)` | Origination | Ratio of borrower's total monthly debt payments (excluding mortgage & requested loan) to monthly income (%). | Fixed Obligation to Income Ratio (FOIR) |
| `fico_range_low` | `SMALLINT` | Origination | Lower boundary of the borrower's FICO score range at origination. | CIBIL Score (Lower Band) |
| `fico_range_high` | `SMALLINT` | Origination | Upper boundary of the borrower's FICO score range at origination. | CIBIL Score (Upper Band) |
| `open_acc` | `SMALLINT` | Origination | Number of open credit lines in the borrower's credit file. | Active Tradelines |
| `total_acc` | `SMALLINT` | Origination | Total number of credit lines currently in the borrower's credit file. | Total Bureau Tradelines |
| `revol_bal` | `NUMERIC(14,2)` | Origination | Total credit revolving balance ($). | Outstanding Credit Card / OD Balance |
| `revol_util` | `NUMERIC(6,2)` | Origination | Revolving line utilization rate: amount of credit used relative to all available revolving credit (%). | Credit Card Utilisation Ratio (%) |
| `delinq_2yrs` | `SMALLINT` | Origination | Number of 30+ days past-due incidences of delinquency in the borrower's credit file over the past 2 years. | 30+ DPD Count (Last 24 Months) |
| `inq_last_6mths` | `SMALLINT` | Origination | Number of credit inquiries in past 6 months (excluding auto and mortgage inquiries). | Bureau Hard Enquiries (6M) |
| `pub_rec` | `SMALLINT` | Origination | Number of derogatory public records. | Adverse Bureau Records |
| `pub_rec_bankruptcies` | `SMALLINT` | Origination | Number of public record bankruptcies. | Insolvency / Write-off History |

---

## 5. Post-Origination: Loan Performance & Outcomes (9 Columns)
> **Data Leakage Guardrail:** These fields are recorded *after* loan disbursement. They are strictly prohibited as borrower risk drivers and are used exclusively to define target outcomes, realised losses, and recovery rates.

| Column Name | Data Type | Timing | Description | Indian BFSI Equivalent |
| :--- | :--- | :--- | :--- | :--- |
| `loan_status` | `VARCHAR(60)` | Post-Origination | Current or final status of the loan (`Fully Paid`, `Charged Off`, `Current`, etc.). | Account Status (Standard / NPA / Write-Off) |
| `out_prncp` | `NUMERIC(12,2)` | Post-Origination | Remaining outstanding principal for total amount funded ($). | Principal Outstanding (POS) |
| `total_pymnt` | `NUMERIC(12,2)` | Post-Origination | Payments received to date for total amount funded ($). | Total Collections Received |
| `total_rec_prncp` | `NUMERIC(12,2)` | Post-Origination | Principal received to date ($). | Principal Recovered / Repaid |
| `total_rec_int` | `NUMERIC(12,2)` | Post-Origination | Interest received to date ($). | Interest Income Earned |
| `recoveries` | `NUMERIC(12,2)` | Post-Origination | Post charge-off gross recovery ($). | Post-Write-Off Recovery |
| `collection_recovery_fee` | `NUMERIC(12,2)` | Post-Origination | Post charge-off collection fee ($). | Collection Agency / Legal Fee |
| `last_pymnt_d` | `DATE` | Post-Origination | Last month payment was received. | Last Payment Date |
| `last_pymnt_amnt` | `NUMERIC(12,2)` | Post-Origination | Last total payment amount received ($). | Last EMI / Collection Amount |