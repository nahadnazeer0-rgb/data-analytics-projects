/* =====================================================================
   Retail Sales Performance & RFM Customer Segmentation
   Dataset : Online Retail II, sheet "Year 2010-2011" (cleaned)
   Period  : 2010-12-01 to 2011-12-09
   Database: SQLite (3.25+ required for window functions)
   Table   : sales
   Columns : Invoice, StockCode, Description, Quantity, InvoiceDate,
             Price, CustomerID, Country, Revenue, Month
   Notes   : - Revenue = Quantity * Price (GBP)
             - Cancellations, duplicates, zero/negative price or quantity
               and non-product stock codes were removed during cleaning
             - CustomerID is blank for about 25% of rows (kept for revenue
               analysis, excluded from customer-level analysis)
             - December 2011 is a partial month (data ends on 9 Dec),
               so it is excluded from trend and growth comparisons
   ===================================================================== */


/* ---------------------------------------------------------------------
   0. SANITY CHECK
   Business question: Did the import work correctly?
   Expected: 522,709 rows | 10,254,956.13 revenue | 19,776 orders |
             4,334 customers
   --------------------------------------------------------------------- */
SELECT COUNT(*)                    AS total_rows,
       ROUND(SUM(Revenue), 2)      AS total_revenue,
       COUNT(DISTINCT Invoice)     AS total_orders,
       COUNT(DISTINCT CustomerID)  AS total_customers
FROM sales;


/* ---------------------------------------------------------------------
   1. MONTHLY REVENUE AND MONTH-OVER-MONTH GROWTH
   Business question: How does revenue trend through the year, and when
   is the peak season?
   Note: 2011-12 excluded because it is a partial month.
   --------------------------------------------------------------------- */
WITH monthly AS (
    SELECT Month,
           SUM(Revenue) AS revenue
    FROM sales
    WHERE Month <> '2011-12'
    GROUP BY Month
)
SELECT Month,
       ROUND(revenue, 0) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY Month))
             / LAG(revenue) OVER (ORDER BY Month), 1) AS mom_growth_pct
FROM monthly
ORDER BY Month;


/* ---------------------------------------------------------------------
   2. TOP 10 PRODUCTS BY REVENUE
   Business question: Which products drive the most revenue?
   Caution: a product with very high revenue may come from a single huge
   order, so check order counts before calling it a bestseller.
   --------------------------------------------------------------------- */
SELECT Description,
       ROUND(SUM(Revenue), 0)       AS revenue,
       SUM(Quantity)                AS units_sold,
       COUNT(DISTINCT Invoice)      AS orders
FROM sales
GROUP BY Description
ORDER BY revenue DESC
LIMIT 10;


/* ---------------------------------------------------------------------
   3. TOP 10 CUSTOMERS BY REVENUE
   Business question: Who are the most valuable customers?
   Blank CustomerIDs are excluded.
   --------------------------------------------------------------------- */
SELECT CustomerID,
       ROUND(SUM(Revenue), 0)       AS revenue,
       COUNT(DISTINCT Invoice)      AS orders
FROM sales
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY revenue DESC
LIMIT 10;


/* ---------------------------------------------------------------------
   4. REVENUE BY COUNTRY WITH SHARE OF TOTAL
   Business question: How dependent is the business on the UK, and which
   export markets matter most?
   --------------------------------------------------------------------- */
SELECT Country,
       ROUND(SUM(Revenue), 0) AS revenue,
       ROUND(100.0 * SUM(Revenue) / (SELECT SUM(Revenue) FROM sales), 1) AS share_pct
FROM sales
GROUP BY Country
ORDER BY revenue DESC
LIMIT 10;


/* ---------------------------------------------------------------------
   5. AVERAGE ORDER VALUE (AOV): UK VS NON-UK
   Business question: Do overseas customers place larger orders?
   Expected: about 487 (UK) vs about 815 (Non-UK)
   --------------------------------------------------------------------- */
SELECT CASE WHEN Country = 'United Kingdom' THEN 'UK' ELSE 'Non-UK' END AS region,
       ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 0) AS avg_order_value
FROM sales
GROUP BY region;


/* ---------------------------------------------------------------------
   6. OVERALL AVERAGE ORDER VALUE
   Business question: What does a typical order bring in?
   Expected: about 519
   --------------------------------------------------------------------- */
SELECT ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 0) AS avg_order_value
FROM sales;


/* ---------------------------------------------------------------------
   7. REPEAT PURCHASE RATE
   Business question: What share of customers buy more than once?
   Expected: about 65.3%
   --------------------------------------------------------------------- */
SELECT ROUND(100.0 * SUM(CASE WHEN n > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_rate_pct
FROM (
    SELECT CustomerID,
           COUNT(DISTINCT Invoice) AS n
    FROM sales
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
);


/* ---------------------------------------------------------------------
   8. CUSTOMER CONCENTRATION (TOP 10% AND TOP 20% OF CUSTOMERS)
   Business question: How much revenue comes from the best customers?
   Expected: about 61% (top 10%) and about 75% (top 20%)
   --------------------------------------------------------------------- */
WITH cust AS (
    SELECT CustomerID,
           SUM(Revenue) AS revenue
    FROM sales
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
),
ranked AS (
    SELECT revenue,
           NTILE(10) OVER (ORDER BY revenue DESC) AS decile
    FROM cust
)
SELECT ROUND(100.0 * SUM(CASE WHEN decile = 1 THEN revenue END) / SUM(revenue), 1)  AS top10_pct_share,
       ROUND(100.0 * SUM(CASE WHEN decile <= 2 THEN revenue END) / SUM(revenue), 1) AS top20_pct_share
FROM ranked;


/* ---------------------------------------------------------------------
   9. REVENUE BY WEEKDAY
   Business question: Which days are strongest for sales?
   Note: SQLite strftime('%w') returns 0 = Sunday ... 6 = Saturday.
   There are no Saturday sales in this data.
   --------------------------------------------------------------------- */
SELECT CASE strftime('%w', InvoiceDate)
           WHEN '0' THEN 'Sunday'    WHEN '1' THEN 'Monday'
           WHEN '2' THEN 'Tuesday'   WHEN '3' THEN 'Wednesday'
           WHEN '4' THEN 'Thursday'  WHEN '5' THEN 'Friday'
           WHEN '6' THEN 'Saturday'
       END AS weekday,
       ROUND(SUM(Revenue), 0) AS revenue,
       ROUND(100.0 * SUM(Revenue) / (SELECT SUM(Revenue) FROM sales), 1) AS share_pct
FROM sales
GROUP BY strftime('%w', InvoiceDate)
ORDER BY revenue DESC;


/* ---------------------------------------------------------------------
   10. RFM SCORES (RECENCY, FREQUENCY, MONETARY)
   Business question: How do we segment customers by value and activity?
   - Snapshot date is '2011-12-10' (last invoice date + 1 day)
   - Recency  = days since the customer's last purchase (lower is better)
   - Frequency = number of distinct invoices
   - Monetary = total revenue
   - Scores 1 to 5 via NTILE(5). Recency is sorted DESC so that the most
     recent buyers get the highest score (5).
   - Ties in Frequency are split arbitrarily by NTILE, so small
     differences versus other tools are normal.
   Expected top customer: 14646 (about 279K revenue, 72 orders, 5/5/5)
   --------------------------------------------------------------------- */
WITH rfm AS (
    SELECT CustomerID,
           CAST(julianday('2011-12-10') - julianday(MAX(InvoiceDate)) AS INTEGER) AS recency,
           COUNT(DISTINCT Invoice)  AS frequency,
           ROUND(SUM(Revenue), 2)   AS monetary
    FROM sales
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
)
SELECT CustomerID,
       recency,
       frequency,
       monetary,
       NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
       NTILE(5) OVER (ORDER BY frequency)    AS f_score,
       NTILE(5) OVER (ORDER BY monetary)     AS m_score
FROM rfm
ORDER BY monetary DESC;
