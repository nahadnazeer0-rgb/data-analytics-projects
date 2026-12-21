Retail Sales Performance & Customer Segmentation (RFM)

An end-to-end data analytics project that takes raw online retail transactions from a messy Excel file to a decision-ready Power BI dashboard. It uses Excel, SQL (SQLite), Python (Pandas, Matplotlib) and Power BI.

Headline finding: Champions are about 26% of customers but about 66% of revenue, and September to November generates about 37% of annual revenue. Retention of top customers and Q4 readiness matter most.

Table of Contents

1.Business Problem

2.Dataset

3.Tools Used

4.Project Workflow

5.Data Cleaning

5.SQL Analysis

6.Python Analysis and RFM Segmentation

7.Power BI Dashboard

8.Key Insights

9.Recommendations

10.Limitations

11.Repository Structure

1. Business Problem

A UK-based online retailer selling giftware, much of it to wholesale customers, wants to understand:

How does revenue change through the year, and when is the peak season?
Which countries and products drive the most revenue?
Who are the most valuable customers, and how much of the business depends on them?
Which customers are at risk of leaving, and who should be targeted for retention?

2. Dataset
Source: Online Retail II dataset (UCI Machine Learning Repository / Kaggle)
Scope used: the "Year 2010-2011" sheet only (1 Dec 2010 to 9 Dec 2011)
Raw size: 541,910 transaction lines, 8 columns
Column	Description
Invoice	Invoice number. Starts with "C" if the invoice is a cancellation
StockCode	Product code
Description	Product name
Quantity	Units per line
InvoiceDate	Date and time of the invoice
Price	Unit price in GBP
Customer ID	Customer identifier (blank for many rows)
Country	Customer country

Note: the dataset has no cost data, so profit cannot be calculated. All analysis uses Revenue = Quantity x Price.

3. Tools Used
Tool	Purpose
Excel	Data profiling, first-pass cleaning, helper columns, pivot table of monthly revenue
SQL (SQLite)	Business queries: trends, top products and customers, AOV, repeat rate, RFM scores
Python (Pandas, Matplotlib)	Final cleaning checks, exploration, RFM segmentation, charts
Power BI	Two-page interactive dashboard
4. Project Workflow
Raw Excel  ->  Excel cleaning + pivot  ->  Cleaned workbook / CSV
                                               |
                       +-----------------------+----------------------+
                       v                                              v
                SQL (SQLite)                                Python notebook
        business queries + RFM scores                 exploration + RFM segments
                       |                                              |
                       +----------------------+-----------------------+
                                              v
                                   Power BI dashboard
                                              v
                              Insights and recommendations
5. Data Cleaning

Cleaning rules were applied to the 541,910 raw rows. Each step was logged.

Step	Rows affected
Raw rows	541,910
Exact duplicate rows removed	5,268
Cancellations removed (Invoice starts with "C")	9,251
Rows with Quantity <= 0 or Price <= 0 removed	2,512
Non-product stock codes removed (POST, D, M, BANK CHARGES, DOT, CRUK, S, AMAZONFEE, B, PADS)	2,170
Clean rows kept	522,709

Columns added: Revenue (Quantity x Price) and Month (yyyy-mm).

Decisions worth noting:

Duplicates were defined as rows identical across all 8 columns. Removing by Invoice alone would wrongly delete valid line items.
Cancellations were removed from the sales data but kept in a separate sheet for a possible returns analysis.
Blank Customer IDs (131,426 rows) were kept for revenue, product and country analysis, and excluded from customer-level analysis such as RFM.
December 2011 is a partial month (data ends on 9 Dec), so it is excluded from trend and growth comparisons.

Outcome: 522,709 clean rows, 19,776 orders, 4,334 identified customers, 38 countries, and total revenue of about GBP 10.25M.

6. SQL Analysis

The cleaned data was loaded into SQLite as a table named sales. The full script is in sql/retail_analysis.sql, with a comment above each query stating the business question.

#	Query	Technique
0	Sanity check against known totals	Aggregates
1	Monthly revenue and month-over-month growth	CTE, LAG() window function
2	Top 10 products by revenue	GROUP BY, ORDER BY, LIMIT
3	Top 10 customers by revenue	Aggregates with filtering
4	Revenue by country with share of total	Subquery
5	Average order value, UK vs non-UK	CASE WHEN
6	Overall average order value	Aggregates
7	Repeat purchase rate	Nested subquery
8	Customer concentration (top 10% / 20%)	NTILE(10)
9	Revenue by weekday	strftime
10	RFM scores	CTE, julianday, NTILE(5)

Every query was verified against the Python results.

7. Python Analysis and RFM Segmentation

The notebook is in notebooks/retail_rfm_analysis.ipynb.

Exploration
Monthly revenue trend, top countries and products, average order value, trading by weekday and hour.
RFM methodology

RFM scores each customer on three behaviours:

Metric	Definition
Recency	Days between the customer's last purchase and the snapshot date (10 Dec 2011)
Frequency	Number of distinct invoices
Monetary	Total revenue

Each metric is scored from 1 to 5 using quintiles (pd.qcut). Recency is scored in reverse so that recent buyers score highest. Ranks are used before binning because many customers share the same frequency.

Segments
Segment	Rule
Champions	R >= 4 and F >= 4
Loyal	R >= 3 and F >= 3 (not Champions)
At Risk	R <= 2 and F >= 3
Lost	R <= 2 and F <= 2
Potential	Everyone else
Segment results
Segment	Customers	% of customers	% of revenue	Avg days since last order	Avg orders
Champions	1,117	25.8%	66.1%	12	10.0
Loyal	826	19.1%	15.3%	37	3.6
At Risk	657	15.2%	9.3%	150	3.4
Lost	1,077	24.9%	5.9%	217	1.1
Potential	657	15.2%	3.4%	36	1.2
Validation with K-Means

K-Means (on log-scaled R, F, M values) was used as a cross-check. It independently found a small high-value group of about 690 customers buying every ~11 days with about 14 orders each, and a large lapsed group of about 1,640 customers with about 1 order and about 180 days of inactivity. These match the rule-based Champions and Lost segments.

8. Power BI Dashboard

Dashboard file: dashboard/Retail_Dashboard.pbix

Data model: Sales and RFM tables joined on CustomerID (one-to-many, RFM on the "one" side).

Key DAX measures: Total Revenue, Total Orders, Total Customers, Avg Order Value, UK Share, Segment Revenue, Segment Customers, Revenue Share %, Customer Share %, Repeat Customer %.

Page 1: Executive Overview

KPI cards (revenue, orders, customers, AOV), monthly revenue trend (December 2011 excluded), top 10 countries, top 10 products, and country and month slicers.

Executive Overview

Page 2: Customer Segments

Segment slicer, revenue share and customer count by segment, a segment summary table, and a top 10 customers table (Top N filter on monetary value).

Customer Segments

9. Key Insights
Strong Q4 seasonality. September to November produced about 37% of revenue for Dec 2010 to Nov 2011. November alone (about GBP 1.45M) was about 1.8x the average month (about GBP 803K).
The UK dominates. The UK is about 85% of revenue. The next markets are the Netherlands (2.8%), EIRE (2.7%), Germany (2.0%) and France (1.8%).
Export orders are larger. Average order value is about GBP 487 in the UK versus about GBP 815 elsewhere.
Revenue is concentrated. Among 4,334 identified customers, the top 10% generate about 61% of revenue and the top 20% about 75%.
Repeat buying is healthy. About 65% of customers placed more than one order.
Trading pattern. Tuesday and Thursday are the strongest days (about 20 to 21% of revenue each). There are no Saturday sales. About 70% of revenue falls between 10:00 and 15:59.
Champions drive the business. They are about 26% of customers and about 66% of revenue, and buy about every 12 days.
At Risk customers are a win-back opportunity. They were repeat buyers (about 3.4 orders) but have been inactive for about 150 days.
10. Recommendations
Protect Champions: introduce a VIP or loyalty program, early access to new products, and account management for the highest spenders.
Win back At Risk customers: run a targeted email campaign, starting with the highest-spending accounts.
Convert Potential customers: offer an incentive for a second and third purchase to move them toward Loyal.
Do not overspend on Lost customers: they contribute only about 6% of revenue. Use low-cost reactivation only.
Prepare for Q4: plan inventory, staffing and marketing from September, since it drives more than a third of annual revenue.
Grow exports selectively: overseas orders are larger on average, so consider wholesale-style offers for export buyers.
Schedule campaigns on weekday mornings, when most revenue is generated.
11. Limitations
No cost data: only revenue could be analysed, not profit or margin.
One year of data: year-over-year growth cannot be measured, and seasonality is based on a single cycle.
Partial final month: December 2011 covers only 1 to 9 December and was excluded from trends.
Missing Customer IDs: about 25% of rows (about 15% of revenue) have no Customer ID, so customer-level findings cover about 85% of revenue (about GBP 8.74M).
Single large order: one product ("Paper Craft, Little Birdie") ranks second in revenue because of a single very large order, so it should not be read as a consistent bestseller.
RFM thresholds are rule-based and can be tuned. Segment sizes change slightly with different tie-breaking.
12. Repository Structure
retail-sales-rfm-analysis/
|-- README.md
|-- data/
|   |-- Cleaned_Online_Retail_2010_2011.xlsx   # cleaned data, cancellations, quality log
|   |-- clean_sales.csv
|   |-- rfm_segments.csv
|-- sql/
|   |-- retail_analysis.sql
|-- notebooks/
|   |-- retail_rfm_analysis.ipynb
|-- dashboard/
|   |-- Retail_Dashboard.pbix
|   |-- page1_executive_overview.png
|   |-- page2_customer_segments.png

The raw dataset is not included because of its size. Download Online Retail II from the UCI Machine Learning Repository or Kaggle.


Author: Nahad Nazeer | GitHub
