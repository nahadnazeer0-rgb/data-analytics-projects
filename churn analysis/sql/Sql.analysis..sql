-- =====================================================
-- churn_analysis.sql  |  Telco Customer Churn Analysis
-- Table: telco_churn
-- =====================================================


-- 1. Overall Churn Rate & Revenue Lost (Executive Baseline)
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_churn;
-- Finding: ~26.5% overall churn rate, losing ~$139K in monthly recurring revenue.


-- 2. Churn Rate by Contract Type (Where is the friction?)
SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY Contract
ORDER BY churn_rate_pct DESC;
-- Finding: Month-to-month contracts churn at ~42.7%, compared to ~11.3% for 1-year and ~2.8% for 2-year.


-- 3. Churn by Tenure Cohort (When do customers leave?)
SELECT 
    CASE 
        WHEN tenure <= 6 THEN '0-6 Months'
        WHEN tenure <= 12 THEN '7-12 Months'
        WHEN tenure <= 24 THEN '1-2 Years'
        ELSE '2+ Years'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY tenure_group
ORDER BY churn_rate_pct DESC;
-- Finding: Over 50% of customers in the 0-6 month cohort churn, so onboarding is the critical window.


-- 4. Impact of Add-On Services (Product Stickiness)
SELECT 
    TechSupport,
    OnlineSecurity,
    COUNT(*) AS total_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn
WHERE InternetService != 'No'
GROUP BY TechSupport, OnlineSecurity
ORDER BY churn_rate_pct DESC;
-- Finding: Internet users without Tech Support and Online Security churn at nearly 3x the rate of those with both.


-- 5. High-Risk VIP Customer Action List (Who should the retention team call tomorrow?)
SELECT 
    customerID,
    tenure,
    Contract,
    MonthlyCharges,
    InternetService
FROM telco_churn
WHERE Churn = 'No' 
  AND Contract = 'Month-to-month' 
  AND tenure <= 6 
  AND MonthlyCharges > 80
ORDER BY MonthlyCharges DESC
LIMIT 25;
