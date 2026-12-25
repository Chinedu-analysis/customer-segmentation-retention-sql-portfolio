WITH customer_classification AS(
	SELECT
		id,
		CASE
			WHEN total_children = 0 AND total_spend >= 1000 THEN 'Affluent Empty Nesters'
			WHEN total_children > 0 AND total_spend >= 1000 THEN 'High-Value Families'
			WHEN total_spend >= 250 AND total_spend < 1000 THEN 'Core Mid-Tier'
			ELSE 'Low-Value Occasional'
		END AS customer_segments,
		CASE 
			WHEN total_spend >= 1000 THEN 'Priority Target'
			WHEN total_spend < 250 and total_accepted = 0 THEN 'Suppress'
			ELSE 'Nurture'
		END AS suppression_bucket
	FROM cleaned_customers
)
SELECT 
	customer_segments,
	suppression_bucket,
	COUNT(*) AS total_customers,
	ROUND(AVG(total_spend), 2) AS avg_spend,
	ROUND(SUM(numwebpurchases) * 100.0 / NULLIF(SUM(numwebpurchases + numcatalogpurchases + numstorepurchases), 0), 2) AS pct_web_purchases,
	ROUND(SUM(numcatalogpurchases) * 100.0 / NULLIF(SUM(numwebpurchases + numcatalogpurchases + numstorepurchases), 0), 2) AS pct_catalog_purchases,
	ROUND(SUM(numstorepurchases) * 100.0 / NULLIF(SUM(numwebpurchases + numcatalogpurchases + numstorepurchases), 0), 2) AS pct_store_purchases,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY recency) AS median_recency,
	ROUND(AVG(response) * 100, 2)  AS latest_response_rate
FROM cleaned_customers cc
JOIN customer_classification cc2 ON cc.id = cc2.id
GROUP BY customer_segments, suppression_bucket
ORDER BY avg_spend DESC