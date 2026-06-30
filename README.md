# Marketing Campaign Analysis: End-to-End Data Analytics Project

## Project Overview

This project is a full end-to-end data analysis of a marketing campaign dataset sourced from Kaggle (O. Parr-Rud, Business Analytics Using SAS Enterprise Guide and SAS Enterprise Miner, SAS Institute, 2014). The dataset contains CRM data for 2,240 customers across 5 marketing campaigns, including demographics, spending behavior, purchase channels, and campaign response history.

The central business question driving the analysis is who is the customer most likely to respond to the next marketing campaign, and how should the company allocate its marketing budget.

**Tools used:** MySQL Workbench (data cleaning and EDA), Power BI Desktop (dashboard and visualization), DAX (calculated columns and measures). Claude AI was used throughout as a senior analyst mentor, for methodology guidance, code review, interpretation coaching, and quality control of analytical reasoning.

---

## Data Cleaning

**Starting point:** 2,240 rows, 29 columns. **Final dataset:** 2,205 rows, 33 columns (6 derived columns added, 2 constant columns removed).

### Issues Identified and Resolved

**Outliers in Year_Birth:** Three records with birth years 1893, 1899, and 1900 (implying ages of 126 to 133) were removed as clearly invalid data entries.

**Inconsistent categorical values:** `Education` contained "2n Cycle" (typo), corrected to "2nd Cycle". `Marital_Status` contained "YOLO" and "Absurd" (nonsensical entries), set to NULL to preserve the rest of each customer's data. "Alone" was remapped to "Single" as semantically equivalent.

**Income outlier:** One record with Income = 666,666 was identified. The next highest value was 162,397. The customer's spending profile was inconsistent with the stated income, confirming it as a data entry error. The record was removed.

**Null values:** 24 NULL values in `Income` were identified. Two rows with NULL `ID` (primary key) were removed as unrecoverable.

**Constant columns:** `Z_CostContact` (all values = 3) and `Z_Revenue` (all values = 11) carried no discriminating information and were dropped.

**Column type corrections:** `Dt_Customer` was converted from TEXT to DATE. Binary flag columns (`AcceptedCmp1` through `AcceptedCmp5`, `Response`, `Complain`) were converted to TINYINT(1). `Income` was converted to FLOAT to prevent decimal truncation.

### Derived Columns Created

| Column | Logic | Purpose |
|---|---|---|
| `age` | `YEAR(CURDATE()) - Year_Birth` | Demographic segmentation |
| `total_children` | `Kidhome + Teenhome` | Family composition analysis |
| `have_children` | `TRUE if Kidhome > 0 OR Teenhome > 0` | Binary family flag for grouping |
| `years_as_customer` | `YEAR(CURDATE()) - YEAR(Dt_Customer)` | Customer tenure (low variance: 12 to 14 years) |
| `total_spent` | Sum of all 6 product category columns | Aggregate spending metric |
| `total_offers_accepted` | Sum of `AcceptedCmp1` through `AcceptedCmp5` | Historical campaign engagement |

---

## Exploratory Data Analysis

### Block 1: Descriptive Statistics

**Income:** Mean 51,955 euros, median 51,371 euros. The close alignment indicates a symmetric distribution, meaning the average is a reliable representation of the typical customer. Range: 1,730 to 162,397 euros.

**Age:** Mean 57.1, median 56. The customer base is predominantly mature (range 30 to 86), centered around the late 50s. This has direct implications for channel strategy and messaging.

**Total Spent:** Mean 607 euros, median 396 euros. The significant gap (mean 53% higher than median) reveals a right-skewed distribution, where a minority of high-spending customers inflates the average. The median is the more honest metric for the typical customer's spending.

**Recency:** Mean 49 days, median 49 days. Near-perfect symmetry across the full range (0 to 99 days), suggesting a roughly uniform distribution: the customer base is evenly spread between recently active and dormant.

**Customer Profile (typical):** University-educated (around 88% hold a Graduation, Master, or PhD), living with a partner (around 65% Married or Together), household income around 51 to 52K euros, median spending of 396 euros over 2 years.

**Purchase Channels:** Store dominates (avg 5.8 purchases), followed by Web (4.1), Catalog (2.7), and Deals (2.3). Web visits average 5.3 per month but convert to only 4.1 purchases, a potential conversion optimization opportunity, though causality cannot be established from this data alone.

### Block 2: Segmentation Analysis

**Spending by Age Bracket:**

| Bracket | Age Range | Avg Spend |
|---|---|---|
| Elderly | over 70 | 744 euros |
| Senior Adults | 50 to 70 | 604 euros |
| Adults | 30 to 50 | 540 euros |

Older customers spend more, likely driven by fewer dependent children and greater disposable income rather than age itself.

**Spending by Income Bracket:**

| Bracket | Income Range | Avg Spend | Customer Count |
|---|---|---|---|
| High | over 65K | 1,289 euros | 672 |
| Medium | 40 to 65K | 504 euros | 804 |
| Low | up to 40K | 94 euros | 729 |

The High bracket spends almost 14 times more than the Low bracket. In aggregate, 672 High-income customers generate around 865K euros in total spending, nearly equal to the Medium and Low brackets combined (around 472K euros). This is the strongest argument for prioritizing the High segment in marketing budget allocation.

**Spending by Children:**

| Segment | Avg Spend |
|---|---|
| No children | 1,104 euros |
| With children | 409 euros |

Customers without children spend almost 3 times more, driven by higher disposable income and fewer mandatory household expenses.

**Channels by Education:** Store is the dominant channel across all education levels. PhD customers use all channels at higher rates than any other segment, suggesting broader engagement rather than channel preference. Basic education customers show minimal channel activity overall.

**Product Categories by Marital Status:** Wine is the top-spending category across every marital status segment. Widow customers spend the most across nearly all categories, consistent with the high-value profile of older, single, childless customers with high disposable income.

### Block 3: Campaign Response Analysis

**Overall Campaign Performance:**

| Campaign | Response Rate |
|---|---|
| Campaign 1 | 6.4% |
| Campaign 2 | 1.4% |
| Campaign 3 | 7.3% |
| Campaign 4 | 7.4% |
| Campaign 5 | 7.3% |
| Last Campaign (Response) | 15.0% |

79.3% of customers never accepted any offer across all 5 campaigns. The last campaign achieved nearly double the response rate of any previous campaign.

**Responders vs Non-Responders:**

| Metric | Responders | Non-Responders |
|---|---|---|
| Avg Income | around 60K | around 50K |
| Avg Spend | around 950 | around 550 |
| Avg Age | around 57 | around 57 |

Income and spending clearly distinguish responders from non-responders. Age is not a discriminant: both groups have virtually identical age distributions.

**Response Rate by Education:** PhD leads at 21%, followed by Master (15%), Graduation (14%), 2nd Cycle (11%), and Basic (4%). However, Graduation produces the highest absolute volume of responders (151 vs PhD's 99) due to its larger population, an important distinction between efficiency and impact.

**Response Rate by Marital Status:** Widow (24%) and Single (23%) lead, with Married and Together both at 11%. This aligns with the concept of decision-making autonomy: individuals who don't negotiate purchases with a partner show higher campaign responsiveness.

**Campaign 2 Anomaly:** The 30 customers who responded to Campaign 2 (1.4% rate) show high income (avg 71K) and high spending (avg 1,308), but the sample size (n=30) is too small for statistically robust conclusions. Any observed patterns should be treated as indicative, not definitive.

---

## High-Value Customer Profile

Synthesizing all three analysis blocks, the ideal target customer for future campaigns is:

- **Age:** 55+ (higher spending, fewer dependents)
- **Marital Status:** Widowed or Single (decision-making autonomy, higher campaign responsiveness)
- **Education:** University degree or higher (PhD shows highest response rate)
- **Income:** High bracket (over 65K) generates disproportionate value
- **Children:** None at home, significantly higher disposable income
- **Channel:** Store-primary, with catalog and web as secondary touchpoints
- **Recency:** Low (recently active customers)

---

## Strategic Recommendations

1. **Prioritize the High-income segment** for premium campaign investment. 672 customers generate around 865K euros in total spending, nearly matching the other two brackets combined.

2. **Upselling strategy for the Medium segment.** 804 customers spend 504 euros on average. Moving this segment even modestly upward (for example to 700 euros average) would generate around 160K euros in incremental value without acquiring a single new customer.

3. **Minimal investment in the Low segment.** 94 euros average spending with limited capacity to increase, regardless of campaign intensity.

4. **Target Single and Widowed customers** for future campaigns. 23 to 24% response rates vs 11% for couples. The decision-making autonomy factor makes these segments significantly more responsive.

5. **Store channel remains the primary touchpoint.** Invest in in-store campaign visibility. The web channel shows a visit-to-purchase gap worth investigating for conversion optimization.

6. **Wine is the universal anchor category,** dominant across every demographic segment. Campaign offers anchored to wine products are likely to generate the broadest response.

---

## Dashboard

Built in Power BI Desktop with live MySQL database connection. Three pages with synchronized slicers (Age Bracket, Income Bracket) controlled from the Overview page.

**Page 1, Overview:** KPI cards (Avg Spend, Avg Income, Avg Age, Total Customers, Response Rate), customer distribution by Education and Marital Status, interactive slicers.

**Page 2, Customer Segmentation:** Spending by age bracket, income bracket, and children status. Channel usage by education level. Product category spending by marital status.

**Page 3, Campaign Analysis:** Responders vs Non-Responders comparison (spend, income, age). Response rate by Education and Marital Status. Detailed table of Campaign 2 respondents.

(Dashboard labels are in Italian as originally built; screenshots below.)

![Overview Page](screenshots/01_overview.png)

![Customer Segmentation Page](screenshots/02_customer_segmentation.png)

![Campaign Analysis Page](screenshots/03_campaign_analysis.png)

---

## Tools & Methodology

| Phase | Tool | Key Techniques |
|---|---|---|
| Data Cleaning | MySQL 8.0 / Workbench | ALTER TABLE, DELETE with WHERE validation, UPDATE, column type casting, DESCRIBE |
| EDA | MySQL 8.0 | CTEs, ROW_NUMBER(), COUNT() OVER(), CASE WHEN, GROUP BY with aggregate functions, subqueries for percentages, cross joins for median calculation |
| Visualization | Power BI Desktop | DAX measures (AVERAGE, SUM, SWITCH), calculated columns, clustered and stacked bar charts, KPI cards, synchronized slicers, MySQL live connection |
| AI Assistance | Claude (Anthropic) | Used as a senior analyst mentor for methodology guidance, code review, statistical interpretation, and quality assurance throughout all project phases |

---

## Lessons Learned

- **Always create a backup** of the original dataset before any destructive operation. This was missed initially and noted as a process improvement.
- **Never DELETE rows because of a single dirty field.** The correct approach is to UPDATE the field to NULL or a normalized value, preserving the rest of the customer's data.
- **Median vs Mean matters.** Total spending (mean 607 euros vs median 396 euros) showed a 53% gap. Using the mean would have given a misleading picture of the typical customer.
- **Sample size awareness.** The Campaign 2 analysis (n=30) demonstrated that even interesting patterns are not conclusions when the sample is too small for statistical robustness.
- **MySQL Workbench exports are limited to 1,000 rows by default.** Always verify row counts with `SELECT COUNT(*)` before trusting an export.
- **In Power BI, understand the difference between measures and calculated columns.** Measures aggregate dynamically based on filter context, calculated columns are fixed per row. Using the wrong one produces errors or misleading results.

---

## Repository Structure

```
data/
  marketing_campaign_raw.csv          Original dataset (2,240 rows)
  marketing_campaign_cleaned.csv      Cleaned dataset (2,205 rows, 33 columns)
sql/
  01_data_cleaning.sql                Full cleaning script with comments
  02_eda_descriptive_stats.sql        Block 1: descriptive statistics
  03_eda_segmentation.sql             Block 2: customer segmentation
  04_eda_campaign_analysis.sql        Block 3: campaign response analysis
powerbi/
  marketing_campaign_dashboard.pbix   Power BI dashboard file
screenshots/
  01_overview.png
  02_customer_segmentation.png
  03_campaign_analysis.png
README.md                             This file
```
