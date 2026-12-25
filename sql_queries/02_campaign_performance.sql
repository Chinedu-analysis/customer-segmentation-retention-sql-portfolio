WITH customer_classification AS(
	SELECT
		id,
		CASE
		WHEN total_children = 0 AND total_spend >= 1000 THEN 'Affluent Empty Nesters'
		WHEN total_children > 0 AND total_spend >= 1000 THEN 'High-Value Families'
		WHEN total_spend >= 250 AND total_spend < 1000 THEN 'Core Mid-Tier'
		ELSE 'Low-Value Occasional'
		END AS customer_segments
	FROM cleaned_customers
)
SELECT 
	cc2.customer_segments,
	COUNT(cc.*) AS total_customers,
	ROUND(AVG(acceptedcmp1)* 100, 2) AS cmp1_rate,
	ROUND(AVG(acceptedcmp2)* 100, 2) AS cmp2_rate,
	ROUND(AVG(acceptedcmp3)* 100, 2) AS cmp3_rate,
	ROUND(AVG(acceptedcmp4) * 100, 2)  AS cmp4_rate,
	ROUND(AVG(acceptedcmp5)* 100, 2) AS cmp5_rate,
	ROUND(AVG(response) * 100, 2)  AS latest_response_rate,
	ROUND(COUNT(*) FILTER (WHERE total_accepted > 0) * 100.0 / NULLIF(COUNT(*), 0), 2) AS pct_responded_any,
	ROUND(AVG(total_accepted::numeric) FILTER(WHERE total_accepted > 0), 2) AS avg_accepts_per_responder
FROM cleaned_customers cc
JOIN customer_classification cc2 ON cc.id = cc2.id
GROUP BY cc2.customer_segments
ORDER BY pct_responded_any DESC