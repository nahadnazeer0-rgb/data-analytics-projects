# E-commerce Landing Page A/B Test

**Should the company replace its old landing page with the new one?**

**No.** The new page showed no improvement in conversion, so the recommendation is to keep the old page.

## Results

| Group | Users | Conversion rate |
|---|---|---|
| Control (old page) | 145,274 | 12.04% |
| Treatment (new page) | 145,310 | 11.88% |

- **Lift:** -0.16 percentage points (-1.3% relative)
- **95% confidence interval:** -0.39 to +0.08 points
- **p-value:** 0.19 (two-proportion z-test)


## Decision rule

- Primary metric: conversion rate
- Launch only if p < 0.05 and the lift is at least +0.5 points
- About 68,000 users per group are needed to detect that lift with 80% power

The 0.5 point threshold is an assumption chosen retrospectively for this practice dataset.

## Data

Search Kaggle for "A/B testing ab_data". The file `ab_data.csv` has 294,478 rows with `user_id`, `timestamp`, `group`, `landing_page` and `converted`. The test ran from 2 to 24 January 2017.

## Data cleaning

| Issue | Rows | Action |
|---|---|---|
| Group and page did not match | 3,893 | Removed, as the page assigned to the user is unreliable |
| Repeat user remaining | 1 | Kept the first visit |

The clean data has 290,584 rows, one per user.

All users with a mismatched row also had a correctly matched row, so they may have seen both pages. Removing them entirely gives the same conclusion (lift -0.14 points, p = 0.23).

## Checks and trends

- **Sample ratio:** the 50/50 split holds (p = 0.95)
- **Daily trend:** the new page was ahead on only 7 of 23 dates, with no consistent winner

## Recommendation and next steps

1. Keep the old page.
2. Fix the page assignment bug and confirm with an A/A test.
3. Test one specific change, such as the call-to-action, with at least 68,000 users per group for two full weeks.
4. Track revenue per visitor as a guardrail metric.

## Limitations

- No device, traffic source or revenue data
- Country comparison not performed
- The launch threshold was set after the data was collected

## Tools

SQL (SQLite), Python (pandas, SciPy, statsmodels, Matplotlib), Google Colab

## Repository files

| File | Contents |
|---|---|
| `ab_test_analysis.ipynb` | Full analysis |
| `cleaning.sql` | Data cleaning query |
| `images/daily_conversion.png` | Daily conversion chart |

## How to run

1. Download `ab_data.csv` from Kaggle.
2. Open `ab_test_analysis.ipynb` in Google Colab.
3. Run the cells in order and upload the CSV when prompted.
