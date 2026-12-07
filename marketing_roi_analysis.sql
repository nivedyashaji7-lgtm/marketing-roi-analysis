-- Create database and table 
CREATE DATABASE marketing_ads;
USE marketing_ads;

CREATE TABLE ads_performance (
    `date`          DATE,
    platform        VARCHAR(30),
    campaign_type   VARCHAR(30),
    industry        VARCHAR(30),
    country         VARCHAR(30),
    impressions     INT,
    clicks          INT,
    CTR             DECIMAL(6,4),
    CPC             DECIMAL(10,2),
    ad_spend        DECIMAL(12,2),
    conversions     INT,
    CPA             DECIMAL(10,2),
    revenue         DECIMAL(12,2),
    ROAS            DECIMAL(10,2)
);

-- Check the data
SELECT COUNT(*) FROM ads_performance;

SELECT * FROM ads_performance LIMIT 5;

-- Check the data quality
-- size and data range
SELECT COUNT(*) AS total_rows,
       MIN(`date`) AS first_date,
       MAX(`date`) AS last_date
FROM ads_performance;

-- missing values
SELECT SUM(platform IS NULL)    AS null_platform,
       SUM(ad_spend IS NULL)    AS null_spend,
       SUM(clicks IS NULL)      AS null_clicks,
       SUM(conversions IS NULL) AS null_conversions,
       SUM(revenue IS NULL)     AS null_revenue
FROM ads_performance;

-- duplicate rows
SELECT COUNT(*) - COUNT(DISTINCT CONCAT_WS('|', `date`, platform, campaign_type,
       industry, country, impressions, clicks, ad_spend)) AS duplicate_rows
FROM ads_performance;

-- impossible values
SELECT COUNT(*) AS bad_rows
FROM ads_performance
WHERE ad_spend <= 0 OR clicks <= 0 OR impressions <= 0
   OR revenue < 0 OR conversions > clicks;
  
-- category spelling  
 SELECT 'platform' AS col, platform AS value, COUNT(*) AS n FROM ads_performance GROUP BY platform
UNION ALL
SELECT 'campaign_type', campaign_type, COUNT(*) FROM ads_performance GROUP BY campaign_type
UNION ALL
SELECT 'industry', industry, COUNT(*) FROM ads_performance GROUP BY industry
UNION ALL
SELECT 'country', country, COUNT(*) FROM ads_performance GROUP BY country;

-- is the ROAS correct?
SELECT COUNT(*) AS wrong_roas
FROM ads_performance
WHERE ABS(ROAS - revenue / ad_spend) > 0.05;

-- Calculate the KPIs
-- overall KPIs
SELECT
    ROUND(SUM(ad_spend), 0)                                      AS total_spend,
    ROUND(SUM(revenue), 0)                                       AS total_revenue,
    SUM(impressions)                                             AS impressions,
    SUM(clicks)                                                  AS clicks,
    SUM(conversions)                                             AS conversions,
    ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct,
    ROUND(SUM(revenue) / SUM(ad_spend), 2)                       AS roas,
    ROUND(SUM(clicks) / SUM(impressions) * 100, 2)               AS ctr_pct,
    ROUND(SUM(ad_spend) / SUM(clicks), 2)                        AS cpc,
    ROUND(SUM(ad_spend) / SUM(conversions), 2)                   AS cpa,
    ROUND(SUM(conversions) / SUM(clicks) * 100, 2)               AS conv_rate_pct
FROM ads_performance;

-- the same KPIs by platform
SELECT
    platform,
    COUNT(*)                                                     AS campaigns,
    ROUND(SUM(ad_spend), 0)                                      AS total_spend,
    ROUND(SUM(revenue), 0)                                       AS total_revenue,
    ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct,
    ROUND(SUM(revenue) / SUM(ad_spend), 2)                       AS roas,
    ROUND(SUM(clicks) / SUM(impressions) * 100, 2)               AS ctr_pct,
    ROUND(SUM(ad_spend) / SUM(clicks), 2)                        AS cpc,
    ROUND(SUM(ad_spend) / SUM(conversions), 2)                   AS cpa,
    ROUND(SUM(conversions) / SUM(clicks) * 100, 2)               AS conv_rate_pct
FROM ads_performance
GROUP BY platform
ORDER BY roi_pct DESC;

-- Find where the money is wasted
-- by campaign type
SELECT campaign_type,
       ROUND(SUM(ad_spend), 0) AS total_spend,
       ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct,
       ROUND(SUM(ad_spend) / SUM(conversions), 2) AS cpa
FROM ads_performance
GROUP BY campaign_type
ORDER BY roi_pct DESC;

-- platform and campaign type together
SELECT platform, campaign_type,
       ROUND(SUM(ad_spend), 0) AS total_spend,
       ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct
FROM ads_performance
GROUP BY platform, campaign_type
ORDER BY roi_pct DESC;

-- by country
SELECT country,
       ROUND(SUM(ad_spend), 0) AS total_spend,
       ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct
FROM ads_performance
GROUP BY country
ORDER BY roi_pct DESC;

-- campaigns that lost money
SELECT platform,
       COUNT(*) AS losing_campaigns,
       ROUND(SUM(ad_spend), 0) AS spend_on_them,
       ROUND(SUM(revenue), 0) AS revenue_from_them
FROM ads_performance
WHERE revenue < ad_spend
GROUP BY platform;

-- Trend over time, and why the USA is low
--  monthly ROI
SELECT DATE_FORMAT(`date`, '%Y-%m') AS month,
       ROUND(SUM(ad_spend), 0) AS total_spend,
       ROUND((SUM(revenue) - SUM(ad_spend)) / SUM(ad_spend) * 100, 1) AS roi_pct
FROM ads_performance
GROUP BY month
ORDER BY month;

-- cost and conversion by country
SELECT country,
       ROUND(SUM(ad_spend) / SUM(clicks), 2) AS cpc,
       ROUND(SUM(conversions) / SUM(clicks) * 100, 2) AS conv_rate_pct,
       ROUND(SUM(revenue) / SUM(conversions), 2) AS revenue_per_conversion
FROM ads_performance
GROUP BY country
ORDER BY cpc DESC;

-- Ranking and a what-if test
-- rank campaign types inside each platform
WITH combo AS (
    SELECT platform, campaign_type,
           SUM(ad_spend) AS spend,
           SUM(revenue)  AS revenue
    FROM ads_performance
    GROUP BY platform, campaign_type
)
SELECT platform, campaign_type,
       ROUND(spend, 0) AS spend,
       ROUND((revenue - spend) / spend * 100, 1) AS roi_pct,
       RANK() OVER (PARTITION BY platform
                    ORDER BY (revenue - spend) / spend DESC) AS rank_in_platform
FROM combo
ORDER BY platform, rank_in_platform;

-- what if 10% of Google spend moved to TikTok?
WITH p AS (
    SELECT platform,
           SUM(ad_spend) AS spend,
           SUM(revenue) / SUM(ad_spend) AS roas
    FROM ads_performance
    GROUP BY platform
)
SELECT ROUND(g.spend * 0.10, 0)                      AS moved_spend,
       ROUND(g.spend * 0.10 * g.roas, 0)             AS revenue_lost_google,
       ROUND(g.spend * 0.10 * t.roas, 0)             AS revenue_gained_tiktok,
       ROUND(g.spend * 0.10 * (t.roas - g.roas), 0)  AS net_revenue_change
FROM p g
JOIN p t ON g.platform = 'Google Ads' AND t.platform = 'TikTok Ads';