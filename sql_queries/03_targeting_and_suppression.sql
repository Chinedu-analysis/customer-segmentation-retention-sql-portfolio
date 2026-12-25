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
	ROUND(COUNT(*):: NUMERIC/ (SELECT COUNT(*) FROM cleaned_customers), 4) * 100 AS pct_customers,
	SUM(total_spend) AS sum_of_total_spend,
	ROUND(SUM(total_spend)::NUMERIC/ (SELECT SUM(total_spend) FROM cleaned_customers), 4) * 100 AS pct_total_spend,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY recency) AS median_recency,
	ROUND(AVG(numwebvisitsmonth), 2) AS avg_web_visits_month
FROM cleaned_customers
JOIN customer_classification ON cleaned_customers.id = customer_classification.id
GROUP BY customer_segments, suppression_bucket
ORDER BY SUM(total_spend) DESC