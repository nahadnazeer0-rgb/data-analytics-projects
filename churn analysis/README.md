"Telecom Customer Churn & Retention Strategy"

Executive Summary-
A subscription telecom provider faces a 26.54% churn rate across 7,043 customers, resulting in ~$139.13K in monthly recurring revenue (MRR) lost. Using Excel for data cleaning, SQL for cohort and segment analysis, and Power BI for executive reporting, this project identifies key churn drivers and proposes targeted retention actions.

- Role: Business Analyst / Data Analyst
- Tools: Excel (Data Cleaning & Audit Log), SQL (Querying & Segmentation), Power BI (Executive Dashboard)
- Dataset: Telco Customer Churn (7,043 rows, 21 columns)


Key Cleaning Steps(Excel);
- Missing Values (TotalCharges): Replaced 11 blank/space entries (0.15% of rows) where tenure = 0 with 0 to avoid formula errors while retaining new customer records.
- Duplicate Check: Verified zero duplicate customerID records across 7,043 rows.
- Text & Label Standardization: Applied TRIM() and CLEAN() to text columns and mapped SeniorCitizen (0/1) to readable "No" / "Yes" labels for reporting.
- Outlier & Type Validation: Confirmed valid numeric ranges on MonthlyCharges ($18.25 to $118.75) and formatted currency columns properly.

---

Key Analytical Findings (SQL);
1. Contract Type Drives Churn: Month-to-month customers churn at 42.71%, compared to 11.27% for 1-year contracts and 2.83% for 2-year contracts.
2. Early-Tenure Vulnerability: Customers within their first 6 months show the highest churn rate, highlighting onboarding and early value delivery as critical focus areas.
3. Add-On Stickiness: Among internet subscribers, customers without Tech Support or Online Security churn at roughly triple the rate of customers who use protective add-ons.
4. High-Value At-Risk Segment: Filtered active month-to-month subscribers with tenure under or equal to 6 months and monthly charges above $80 to prioritize immediate retention outreach.

---

Business Recommendations
- Month-3 Contract Conversion Offer: Offer month-to-month customers a targeted upgrade incentive (such as a discount on a 1-year plan) at Month 3 before early-lifecycle churn peaks.
- Onboarding & Add-On Trial: Provide a complimentary trial or guided setup for Tech Support and Online Security during initial onboarding to increase switching costs and product stickiness.
- Prioritized Retention Outreach: Route high-charge, short-tenure month-to-month accounts to customer retention specialists for proactive check-ins.

---

Repository Contents
- telco_churn_cleaned.xlsx — Cleaned workbook
- Sql_analysis.sql — SQL queries for KPI calculation, contract/tenure breakdowns, add-on analysis, and high-risk customer lists
- PowerBI-Dashboard_preview.png — Snapshot of the Power BI / Tableau dashboard
- README.md — Project documentation and business summary
