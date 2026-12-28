# Olist E-Commerce Operations & SLA Dashboard (Power BI)

An end-to-end Business Intelligence project on the Brazilian Olist marketplace. It cleans 8 raw tables, builds a data model, and delivers a 3-page Power BI dashboard that answers one business question:

> **Where are orders arriving late, who is causing it, and what does it cost in customer satisfaction?**

**Tools:** Excel (Power Query) · Power BI · DAX · Data modelling

---

## Dashboard preview [Visualization File]

| Executive Summary | Delivery & SLA | Seller & Product Performance |


---

## Table of contents
1. [Business problem](#business-problem)
2. [Dataset](#dataset)
3. [Project workflow](#project-workflow)
4. [Data cleaning](#data-cleaning)
5. [Data model](#data-model)
6. [Key measures (DAX)](#key-measures-dax)
7. [Dashboard pages](#dashboard-pages)
8. [Key findings](#key-findings)
9. [Recommendations](#recommendations)
10. [Assumptions and limitations](#assumptions-and-limitations)
11. [Repository structure](#repository-structure)
12. [How to reproduce](#how-to-reproduce)
13. [Skills demonstrated](#skills-demonstrated)
14. [About me](#about-me)

---

## Business problem

Olist connects small sellers to large online marketplaces in Brazil. Customers get an estimated delivery date at checkout, and every order can be reviewed afterwards. When delivery is slower than promised, customers are less satisfied.

This project is designed to help an operations manager answer:

1. How is the business performing overall (revenue, orders, order value)?
2. How often do orders arrive after the estimated date, and how late are they?
3. Where (state / region) and when (month) is delivery worst?
4. How much does a late delivery hurt the customer's review score?
5. Which sellers and product categories are driving late deliveries and low reviews?

---

## Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). See the dataset page for its license and terms of use.
- **Period:** September 2016 to October 2018 (the first and last months are very sparse).
- **Size:** about 99K orders and 112K order items.
- **Tables used:** orders, order items, order payments, order reviews, customers, sellers, products, and a category translation table. (The geolocation table was not needed.)

---

## Project workflow

```
Raw CSVs (8 tables)
      │
      ▼
Clean & standardise (Excel Power Query)  →  Cleaning log + validation checks
      │
      ▼
Load into Power BI  →  Star-style data model + Date table
      │
      ▼
DAX measures (revenue, SLA, reviews, trends)
      │
      ▼
3-page dashboard  →  Findings & recommendations
```

---

## Data cleaning

Every change is documented in the cleaning log (`Olist_Cleaning_Log.xlsx`): 40 cleaning steps, a list of data-quality issues, every seller city that was corrected, and 22 post-cleaning checks (all pass).

| Table | Rows before | Rows after | Main work |
|---|---:|---:|---|
| orders | 99,441 | 99,441 | Date types; delivery metrics; data-quality flags |
| order_items | 112,650 | 112,650 | Types; `item_total` |
| order_payments | 103,886 | 103,877 | Removed 9 invalid payments; fixed installments |
| order_reviews | 99,224 | 98,673 | Kept the latest review per order; dropped free-text columns |
| customers | 99,441 | 99,441 | City standardisation; region column |
| sellers | 3,095 | 3,095 | Fixed dirty city names (typos, emails, zip numbers) |
| products | 32,951 | 32,951 | English category names; invalid weights set to blank |
| category_translation | 71 | 73 | Added 2 missing categories |

**Key decisions**
- **No orders were deleted.** Orders with missing or illogical dates (for example, a carrier pickup date before the purchase date) are flagged in a `data_quality_flag` column and excluded from the relevant delivery metrics only. This keeps revenue and order counts complete.
- **Delivery metrics only for delivered orders** that have a delivery date. `is_late` is blank for everything else rather than defaulting to 0.
- **One review per order.** Duplicate reviews were removed (latest kept) so reviews join one-to-one with orders.
- **Seller cities** were corrected using the most common customer city for the same zip prefix. Each fix is listed in the log for review.

### New columns created in the data
`is_delivered`, `estimated_days`, `delivery_days`, `delay_days`, `is_late`, `delay_bucket` (On time / 1-3 / 4-7 / 8+ days late), `approval_hours`, `shipping_days`, `item_total`, `sentiment`, `region`, `weight_group`, and a one-row-per-order payments summary.

---

## Data model

`orders` sits at the centre. `order_items` carries the revenue, and a `Date` table (created in DAX) drives all time analysis.

```
              Date
                │ 1
                ▼ *
customers ─1→* orders ─1→* order_items *←1─ products
                │ 1                      *
                ├──────1→ order_reviews   ▲
                └──────1→ payments_by_order
                                          │ 1
                                       sellers
```

- Relationships are one-to-many from the dimension side. `orders`–`order_items` is set to filter in both directions so a seller or product filter also reaches orders and reviews.
- `Date` is marked as the date table, and months are sorted by month number.

---

## Key measures (DAX)

| Measure | Purpose |
|---|---|
| `Revenue` | Sum of item prices |
| `Total Orders` | Distinct orders with at least one item |
| `Avg Order Value` | Revenue per order |
| `Measured Orders` | Orders with a measurable delivery result (the correct base for SLA %) |
| `Late Orders` | Orders delivered after the estimated date |
| `Late Delivery %` / `On-Time %` | SLA performance |
| `Avg Delivery Days` / `Avg Delay Days (late only)` | Speed and severity |
| `Avg Review Score` / `Negative Review %` | Customer satisfaction |
| `Revenue MoM %` | Month-over-month growth using time intelligence |
| `Active Sellers` | Distinct sellers with sales |

Example:

```DAX
Late Delivery % =
DIVIDE([Late Orders], [Measured Orders])

Late Orders =
CALCULATE(
    DISTINCTCOUNT(order_items[order_id]),
    orders[is_late] = 1
)
```

---

## Dashboard pages

### 1. Executive Summary
KPI cards (revenue, orders, average order value, on-time %, review score), monthly revenue trend, top 10 categories, payment method mix, and slicers for year, region and category.

### 2. Delivery & SLA
On-time and late KPIs, order volume and review score by delay bucket, late delivery % by customer state, and the late delivery % trend over time with an overall reference line.

### 3. Seller & Product Performance
Seller scatter plot (revenue vs late %), top 10 sellers table. Sellers with fewer than 30 orders are excluded from rankings to avoid small-sample noise.

---

## Key findings

**Overall performance**
- Total revenue is **R$ 13.59M** across **98,666 orders**, with an average order value of **R$ 137.75**.
- Revenue rose from **R$ 6.16M in 2017** to **R$ 7.39M in 2018** (2018 data runs to the early months of Q4). The peak month was **November 2017** at about **R$ 1.01M**.
- **Health Beauty, Watches Gifts and Bed Bath Table** are the top categories, together about **26%** of revenue.
- About **75%** of orders are paid by credit card and **20%** by boleto.

**Delivery performance**
- **93.2%** of orders arrive on time; **6.8%** are late. Late orders arrive on average **10.6 days** after the estimate.
- The average delivery takes **12.1 days**.

**Impact on customers**

| Delivery result | Orders | Avg review score |
|---|---:|---:|
| On time | 89,936 | 4.29 |
| 1-3 days late | 1,870 | 3.29 |
| 4-7 days late | 1,802 | 2.10 |
| 8+ days late | 2,862 | 1.70 |

Review scores fall sharply with every extra day of delay. An order that is more than a week late scores, on average, about 2.6 points lower than an on-time one.

**Where and when delays happen**
- The **Northeast** has the highest late rate (**12.7%**) against **5.9%** in the South and **6.1%** in the Southeast.
- Worst states: **Alagoas 21.4%**, **Maranhão 17.4%**, **Sergipe 15.2%**. Best: Amazonas 2.8%, Rondônia 2.9%, Amapá 3.0%.
- Late deliveries peaked in **March 2018 (19.0%)**, followed by **February 2018 (14.1%)** and **November 2017 (12.4%, the Black Friday peak)**.

**Sellers and categories**
- **3,095** active sellers; **634** have 30+ orders and generate about **77%** of revenue.
- Of those 634 sellers, **125** are late on more than 10% of orders and **38** on more than 15%.
- The top 10 sellers generate about **13%** of revenue, so revenue is not concentrated in a few sellers.
- One top-5 seller by revenue (S-7c67e144) has the lowest review score of the top 10 (**3.49**), which makes it a high-value seller to fix first.
- **Office Furniture** has the lowest review score among large categories (**3.62**); **Audio** has the highest late rate (**11.8%**).

---

## Recommendations

These follow from the analysis above and should be tested before being treated as proven fixes.

1. **Target the Northeast first.** Review carrier performance and estimated delivery dates for Alagoas, Maranhão and Sergipe, where late rates are two to three times the national average.
2. **Set an SLA scorecard for sellers.** Flag sellers with 30+ orders and a late rate above 10% (125 sellers). Start with high-revenue sellers that also have low review scores.
3. **Plan capacity ahead of peaks.** Late rates rose around Black Friday 2017 and in early 2018. Add carrier capacity and tighter monitoring before peak periods.
4. **Make estimated dates more realistic where delays are chronic.** A more honest promise can reduce the review damage even before actual delivery improves.
5. **Prioritise customer recovery for severe delays.** Orders more than 7 days late average a review score of about 2 or below. Proactive contact or compensation for these orders is where the satisfaction impact is largest.

---

## Assumptions and limitations

- **Definition of late:** an order is late when it is delivered at least one full day after the estimated delivery date (whole days, truncated).
- **Correlation, not causation:** late deliveries and low reviews move together, but reviews can also reflect product quality or other issues.
- **Incomplete months:** September 2016 to December 2016 and September to October 2018 contain very few orders, so the trend charts are limited to January 2017 – August 2018.
- **Orders without a measurable delivery result** (canceled, not yet delivered, or missing a delivery date) are excluded from SLA percentages but kept in the model.
- **Seller city corrections** that rely on the zip prefix are inferences. Each one is listed in the cleaning log.
- 35 sellers have a state that does not match their zip prefix; these were left unchanged.
- The dataset is a historical, anonymised sample, so results describe 2016–2018 and may not reflect current performance.

---

## How to reproduce

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. Clean each table as documented in `Olist_Cleaning_Log.xlsx`, or use the cleaned files in `data/cleaned/`.
3. Open `Olist_BI_Dashboard.pbix` in Power BI Desktop. If prompted, update the data source paths (**Home → Transform data → Data source settings**) to point to your local `data/cleaned/` folder.
4. Optional: import `theme/Olist_Theme.json` via **View → Themes → Browse for themes**.

---

## Skills demonstrated

- **Data cleaning and validation:** Power Query, duplicate handling, type conversion, data-quality flags, documented cleaning log
- **Data modelling:** relationships, filter direction, date table, key and referential-integrity checks
- **DAX:** measures, `CALCULATE`, time intelligence, ratio and base-population design
- **Dashboard design:** KPI cards, conditional formatting, drill-through, slicers, consistent theme and layout
- **Analysis and communication:** turning data into findings and recommendations, stating assumptions and limitations

---

## About me

**[Nahad Nazeer]** · Aspiring Business / BI / Data Analyst

- Email: [nahadnazeer0@gmail.com]

*Feedback and suggestions are welcome.*
