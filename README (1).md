# Digital Ad Campaign ROI Analysis (SQL + Power BI)

## Business Question
**Which advertising platforms and campaign types give the best return on spend, and where is budget being wasted?**

![Dashboard overview](images/dashboard_overview.png)

## Key Findings
- **TikTok gives the best return.** ROI of **662%**, against Meta 466% and Google 247%. TikTok also has the lowest cost per acquisition (21.67 vs 28.75 for Meta and 48.43 for Google).
- **The budget does not match the returns.** Google takes **57% of spend but brings 41% of revenue**. TikTok takes 24% of spend and brings 37% of revenue.
- **Platform matters more than campaign type.** Every TikTok combination beats every Meta one, and every Meta one beats every Google one. Best: **TikTok + Search (712% ROI)**. Weakest: **Google + Display (216%)**.
- **Conversion rates are almost equal** on all three platforms (4.46% to 4.71%). The ROI gap comes mainly from **cost per click** (TikTok 1.02, Meta 1.32, Google 2.16).
- **136 of 1,800 campaigns (7.6%) lost money.** Google has 93 of them and causes about 84% of the net loss (about 417K).
- **The USA has the lowest ROI (316%)** and the highest spend. Revenue per conversion is about 150, against about 169 in the other countries.
- **ROI is fairly stable through the year** (317% in May to 438% in October), with no clear seasonal pattern.

## Overall KPIs

| KPI | Value |
|---|---|
| Total spend | 11.11M |
| Total revenue | 54.18M |
| ROI | 387.8% |
| ROAS | 4.88 |
| CTR | 3.85% |
| Cost per click | 1.56 |
| Cost per acquisition | 33.99 |
| Conversion rate | 4.58% |

## Recommendations (to test, not to assume)
- **Test moving a small share of Google budget (for example 10%) to TikTok** and measure the result. A best-case estimate is about +2.6M revenue, but it assumes TikTok keeps its ROAS of 7.6 after its budget grows by about 24%. The move still pays off while TikTok's ROAS stays above Google's (3.5), so a small controlled test is the right first step.
- Review **Google Display and Shopping** campaigns first.
- Review the **USA** budget.

## Dataset
- **Source:** [Global Ads Performance (Google, Meta, TikTok)](https://www.kaggle.com/datasets/nudratabbas/global-ads-performance-google-meta-tiktok) by Nudrat Abbas on Kaggle
- **License:** CC0 (public domain)
- **Content:** 1,800 campaign-level rows, 14 columns, January to December 2024: date, platform, campaign type, industry, country, impressions, clicks, CTR, CPC, ad spend, conversions, CPA, revenue, ROAS
- **Important:** the dataset is **synthetic** (generated data). The findings describe patterns in this data and are illustrative, not real-world results. The source does not state the currency; values are shown as $.

## Tools
MySQL (SQL analysis), Power BI (dashboard and DAX measures)

## Method
1. **Loaded** the CSV into a MySQL table (`marketing_ads.ads_performance`).
2. **Checked data quality:** no missing values, duplicates, impossible values or spelling variants. The given ROAS matched revenue ÷ spend for every row.
3. **Calculated KPIs with SQL.** Sums were added first and then divided (ROI, ROAS, CTR, CPC, CPA, conversion rate), so larger campaigns carry more weight than small ones. Averaging row-level ratios would give wrong results.
4. **Analysed** by platform, campaign type, platform × campaign type, country, month, and campaigns that lost money.
5. **Used a CTE and a window function** (`RANK() OVER (PARTITION BY ...)`) to rank campaign types inside each platform, and a what-if query for a budget shift.
6. **Built the Power BI dashboard** with 11 DAX measures, 6 KPI cards, 5 slicers and 5 charts. All dashboard numbers were checked against the SQL results.

## Limitations
- **Synthetic data:** patterns may be cleaner or simpler than in real campaigns.
- **ROI is an average.** It does not show the return of the next dollar spent, which usually falls as spend rises. The budget-shift estimate is therefore an upper limit.
- **No customer-level or time-lag data,** so long-term value is not included.
- The analysis shows what goes **with** higher returns, not what causes them.

## Repository Structure
```
marketing-roi-analysis/
├── README.md
├── data/
│   └── global_ads_performance_dataset.csv
├── sql/
│   └── marketing_roi_analysis.sql
├── dashboard/
│   ├── marketing_roi_dashboard.pbix
│   └── marketing_roi_dashboard.pdf
└── images/
    └── dashboard_overview.png
```

## Author
P S Nivedya | [LinkedIn](https://linkedin.com/in/p-s-nivedya-703236354)
