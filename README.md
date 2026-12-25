# Customer Segmentation & Campaign Retention — SQL Portfolio

## Executive Summary

This portfolio analyzes marketing campaign and purchasing behavior across **2,212 cleaned customer records** (**$1,343,277** in total 2-year spend) to segment customers into actionable value tiers, evaluate historical campaign efficiency (`cmp1`–`cmp5` and the most recent `response`), build a data-backed **targeting vs. suppression framework**, and uncover channel-level retention opportunities.

**Three headline findings emerged:**

1. **Revenue is heavily concentrated in two high-value segments.** *Affluent Empty Nesters* (**17.6%** of customers; n=389) generate **44.3%** of total spend (**$595,696**; **$1,531.35** avg), and *High-Value Families* (**9.4%**; n=208) generate **20.4%** (**$274,124**; **$1,317.90** avg). Together, just **27.0%** of customers drive **64.7%** of revenue, while *Low-Value Occasional* (**42.6%**; n=943) accounts for only **5.5%** (**$73,296**).

2. **Blanket suppression leaves a high-converting active cohort behind.** Within *Low-Value Occasional*, **815 non-responders** (`Suppress` bucket: **36.84%** of customers, **4.60%** of spend, **0.00%** latest response rate) can be safely paused from broad campaigns. However, the remaining **128 buyers** (`Nurture` bucket: `total_accepted >= 1`) are the **most recently active cohort in the entire dataset** (**31-day** median recency vs. **50–51.5 days** elsewhere) and posted a **64.84%** latest campaign response rate—nearly double *Affluent Empty Nesters* (**35.48%**).

3. **Catalog purchasing differentiates high-value tiers, while digital leads reactivation.** *Affluent Empty Nesters* (**31.61%**) and *High-Value Families* (**25.37%**) rely heavily on catalog purchases alongside in-store shopping, whereas the `Suppress` pool buys **58.38%** in-store and only **7.25%** via catalog. Meanwhile, the active `Low-Value Occasional / Nurture` cohort indexes highest on web purchases (**38.53%**) and monthly web visits (**7.24**).

All analysis was conducted in **PostgreSQL 17**, with visualizations built in **Python (Pandas, Matplotlib, Seaborn)**. This project demonstrates the analytical rigor, segmentation judgment, and business communication skills required for Marketing Data Analyst and Business Intelligence Analyst roles.

---

## Overview

This project analyzes customer personality, spend, channel activity, and multi-campaign response history to translate raw CRM data into structured PostgreSQL queries and practical targeting, suppression, and channel-retention recommendations.

**Data Source:** Kaggle — *Customer Personality Analysis / Marketing Campaign Dataset*.

**Scope & Target Metrics:** 2,212 customer records evaluated across four core segments (`Affluent Empty Nesters`, `High-Value Families`, `Core Mid-Tier`, `Low-Value Occasional`), tracking spend share, historical campaign acceptance rates (`acceptedcmp1`–`5`, `response`), repeat engagement depth (`avg_accepts_per_responder`), `median_recency` (days since last purchase), and channel purchase shares (`web`, `catalog`, `store`).

---

## Business Questions

1. **Customer Segmentation & Revenue Concentration:** How are customers distributed across four household/spend tiers, and how does revenue share compare to customer share and median income/spend?
2. **Historical Campaign Performance:** How did each segment convert across `cmp1`–`cmp5` and the most recent campaign (`response`), and which tiers drive broad reach (`pct_responded_any`) and repeat engagement (`avg_accepts_per_responder`)?
3. **Targeting & Suppression Rules:** Who should be **suppressed** from future broad campaigns to cut wasted spend and fatigue, who must be **protected/prioritized**, and how much revenue is put at risk?
4. **Channel Mix & Retention Economics:** Where do purchases actually occur (`web`, `catalog`, `store`) across each segment and action bucket, and what unit economics support a targeted reactivation test?

---

## Analysis Approach

### 1. Customer Segmentation & Revenue Concentration

**Methodology:** Classified customers in a `customer_classification` CTE using `total_children` and `total_spend` thresholds (`>= 1000`, `250–999`, `< 250`), then aggregated `total_customers`, `pct_customers`, `sum_of_total_spend`, `pct_total_spend`, `median_income`, `median_spend`, and `avg_spend`.

**Visualization:**
![Customer Share vs. Revenue Share by Segment](charts/01_customer_vs_revenue_share.png)

**Key Findings:**
- **Affluent Empty Nesters** (n=389, **17.6%**) generate **$595,696** (**44.3%** of spend) with a **$78,285** median income and **$1,495** median spend.
- **Core Mid-Tier** (n=672, **30.4%**) generate **$400,161** (**29.8%** of spend) with a **$57,003.50** median income and **$573.50** median spend.
- **High-Value Families** (n=208, **9.4%**) generate **$274,124** (**20.4%** of spend) with a **$68,706.50** median income and **$1,218.50** median spend.
- **Low-Value Occasional** (n=943, **42.6%**) generate **$73,296** (**5.5%** of spend) with a **$33,622** median income and **$59** median spend.

**Business Insight:**
Treating all four tiers equally means **42.6%** of marketing volume is aimed at customers generating just **5.5%** of revenue. Anchor campaign budgets around the two high-value tiers (**64.7%** of spend) while selectively nurturing mid-tier buyers.

---

### 2. Historical Campaign Performance

**Methodology:** Computed individual campaign conversion rates using `ROUND(AVG(col::numeric) * 100, 2)` across `acceptedcmp1`–`acceptedcmp5` and `response`, alongside `pct_responded_any` (broad reach) and `avg_accepts_per_responder` (repeat engagement depth).

**Visualization:**
![Historical Campaign Acceptance Rates (%) by Segment](charts/02_campaign_acceptance_heatmap.png)

**Key Findings:**
- **Affluent Empty Nesters** lead every responsiveness metric: **59.13%** responded to at least one campaign, averaging **2.03** acceptances per responder, peaking in **Cmp 5** (**32.65%**) and **Latest** (**35.48%**).
- **High-Value Families** show solid broad reach (**37.50%** responded; **1.76** accepts/responder), performing strongest in **Cmp 4** (**17.31%**) and **Latest** (**15.38%**).
- **Core Mid-Tier** converts moderately (**25.00%** responded; **1.38** accepts/responder), peaking in **Latest** (**11.90%**) and **Cmp 4** (**9.52%**).
- **Low-Value Occasional** recorded **0.00%** in both **Cmp 1** and **Cmp 5**, **13.57%** overall reach, and **1.23** accepts/responder—yet lifted to **8.80%** on the **Latest** campaign.

**Business Insight:**
Past campaign creative strongly favored affluent buyers (**Cmp 5**), while the **Latest** campaign broadened appeal across *every* segment. Replicate the offer mechanics from **Latest** and **Cmp 4** when targeting mid-tier and family segments.

---

### 3. Targeting & Suppression Rules

**Methodology:** Combined spend value (`total_spend`) with historical engagement (`total_accepted`) inside the CTE to create a 3-tier `suppression_bucket`: `Priority Target` (`total_spend >= 1000`), `Suppress` (`total_spend < 250 AND total_accepted = 0`), and `Nurture` (`ELSE`). Evaluated pool size, revenue share, `median_recency`, and `avg_web_visits_month`.

**Visualization:**
![Targeting vs. Suppression Pools: Customer Share vs. Revenue Share](charts/03_suppression_pools.png)

**Key Findings:**
- **Priority Target** protects **597 high-value customers** (**26.99%**) and **$869,820** (**64.76%** of total spend).
- **Suppress** isolates **815 low-value non-responders** (**36.84%** of customers) who contribute only **$61,731** (**4.60%** of total spend) with a **50-day** median recency.
- **Low-Value Occasional / Nurture** saves **128 active buyers** (**5.79%** of customers; **0.86%** of spend) from blind suppression—they exhibit the **lowest median recency (31 days)** and **highest monthly web visits (7.24)** of any group.

**Business Insight:**
Pausing the **815 `Suppress` customers** cuts over a third of broad campaign volume while risking less than **5%** of revenue. Keeping the **128 active `Nurture` buyers** in a low-cost digital track preserves a highly engaged audience that a spend-only cutoff would have dropped.

---

### 4. Channel Mix & Retention Economics

**Methodology:** Cross-tabulated `customer_segments` and `suppression_bucket` against purchase channel shares (`numwebpurchases`, `numcatalogpurchases`, `numstorepurchases`), `avg_spend`, `median_recency`, and `latest_response_rate`.

**Visualization:**
![Channel Purchase Mix & Latest Campaign Response](charts/04_channel_mix_and_response.png)

**Key Findings:**
- **Catalog separates high-value from low-value:** *Affluent Empty Nesters* buy **31.61%** via catalog and *High-Value Families* **25.37%**, compared to just **7.25%** for the `Suppress` pool.
- **In-store dominates the `Suppress` pool:** **58.38%** of orders from suppressed customers occur in-store, with **0.00%** response on the latest campaign and **$75.74** average spend.
- **Digital win-back signal:** `Low-Value Occasional / Nurture` (n=128) leads all cohorts in **web purchase share (38.53%)** and **latest response rate (64.84%)** at **$90.35** average spend.

**Business Insight:**
Match channel cost to segment value: invest in **catalog + multi-channel** outreach for `Priority Target` buyers, and route `Low-Value Occasional / Nurture` into **automated, low-cost web/email retention** offers rather than expensive print or broad blasts.

---

## Cross-Cutting Observation

Recency alone sits tightly around **50–51.5 days** across almost every tier, making **spend + campaign responsiveness (`total_accepted`)** the true differentiator for CRM suppression rules. Only when `Low-Value Occasional` is split into `Suppress` vs. `Nurture` does the **31-day** active recency anomaly emerge—demonstrating why combining behavioral value with engagement prevents costly false suppressions.

---

## Strategic Recommendations

- **Pause broad blasts to the `Suppress` pool (n=815):** Reallocate spend away from the **36.84%** of customers generating **4.60%** of revenue and **0.00%** latest campaign response; rely on organic in-store merchandising instead.
- **Run a low-cost digital reactivation test on `Low-Value Occasional / Nurture` (n=128):** Leverage their **64.84%** response rate, **31-day** recency, and **38.53%** web share with automated bundle/upsell offers aimed at lifting average spend above **$90.35**.
- **Prioritize catalog + VIP retention for `Priority Target` (n=597):** Protect the **64.76%** revenue core with tailored catalog and cross-channel campaigns modeled on **Cmp 5** and **Latest**.
- **Track `total_accepted` alongside `total_spend` in CRM dashboards:** Maintain dynamic suppression rules rather than static spend cutoffs so newly engaged buyers automatically graduate into `Nurture`.

---

## Technical Details

| Category | Details |
| :--- | :--- |
| Analysis Tool | PostgreSQL 17 |
| Visualization | Python (Pandas, Matplotlib, Seaborn) |
| Key Metrics | Revenue Share (%), Acceptance Rate (%), Median Recency, Channel Mix (%) |
| Dataset | Kaggle Marketing Campaign / Customer Personality Analysis |
| Records Analyzed | 2,212 cleaned customers across 4 structured SQL analyses |

---

## SQL Code Structure

All analysis queries are organized into modular SQL files inside `/sql`:

- `sql/00_cleaned_customers_view.sql` — Data hygiene and view creation (`cleaned_customers`)
- `sql/01_customer_segmentation.sql` — Customer tiers, headcount/revenue shares, and income/spend medians
- `sql/02_campaign_performance.sql` — Campaign acceptance rates (`cmp1`–`5`, `response`), broad reach, and repeat engagement
- `sql/03_targeting_and_suppression.sql` — `suppression_bucket` logic (`Priority Target`, `Nurture`, `Suppress`) and revenue-at-risk sizing
- `sql/04_channel_and_retention_economics.sql` — Channel purchase shares (`web`, `catalog`, `store`), `median_recency`, and `latest_response_rate`

---

## Methodology Note

**Customer Segment Definitions:** Classified using PostgreSQL `CASE` expressions combining `total_children` and 2-year `total_spend`:
- *Affluent Empty Nesters:* `total_children = 0 AND total_spend >= 1000`
- *High-Value Families:* `total_children > 0 AND total_spend >= 1000`
- *Core Mid-Tier:* `total_spend >= 250 AND total_spend < 1000`
- *Low-Value Occasional:* `ELSE` (`total_spend < 250`)

**Suppression Bucket Logic:**
- `Priority Target`: `total_spend >= 1000`
- `Suppress`: `total_spend < 250 AND total_accepted = 0`
- `Nurture`: `ELSE`

**Statistical Measures:** `median_income`, `median_spend`, and `median_recency` are computed using `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ...)` to avoid distortion from high-spend or long-recency outliers.

---

## Appropriate Use

This project is intended for:
- Marketing campaign targeting, suppression-list design, and budget reallocation benchmarking
- Customer value and channel-mix segmentation analysis
- SQL and Python data analytics portfolio demonstration

This project is **not** intended for:
- Predictive churn or propensity scoring without supervised modeling and out-of-sample validation
- Causal inference on campaign ROI, as historical responses are observational rather than randomized A/B holdouts

---

## Visualizations

All 4 visualizations are available in the `/charts` directory:

| Chart | File Name |
| :--- | :--- |
| Customer Share vs. Revenue Share by Segment | `01_customer_vs_revenue_share.png` |
| Historical Campaign Acceptance Rates (%) by Segment | `02_campaign_acceptance_heatmap.png` |
| Targeting vs. Suppression Pools | `03_suppression_pools.png` |
| Channel Mix & Latest Campaign Response | `04_channel_mix_and_response.png` |

---

*Built with PostgreSQL 17 and Python (Pandas, Matplotlib, Seaborn). Portfolio analysis based on the Kaggle Customer Personality Analysis / Marketing Campaign dataset.*
