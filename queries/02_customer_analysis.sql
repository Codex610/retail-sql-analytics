-- ============================================
-- MODULE 2: Customer Analysis
-- Q4: Top 5 Customers by Revenue
-- (Which customers contribute the most revenue?)
-- ============================================

SELECT
    c.id AS customer_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    c.company AS company,
    c.city AS city,
    c.country_region AS country,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1-od.discount)),2) AS total_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1-od.discount))
          / SUM(SUM(od.quantity * od.unit_price * (1-od.discount))) OVER() * 100,2) AS revenue_pct

FROM customers c 
JOIN orders o         ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
GROUP BY c.id,c.first_name,c.last_name,c.company,c.city,c.country_region
ORDER BY total_revenue DESC
LIMIT 5;


-- ============================================
-- Q5: Average Orders Per Customer
-- (How many orders does each customer place on average?)
-- ============================================

SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.company AS company,
    c.country_region AS country,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)),
            2) AS total_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)) / COUNT(DISTINCT o.id),
            2) AS avg_order_count,
    CASE
        WHEN COUNT(DISTINCT o.id) >= 4 THEN 'High Frequency'
        WHEN COUNT(DISTINCT o.id) = 3 THEN  'Medium Frequency'
        ELSE                                'Low Frequency'
    END AS order_frequency_segments
FROM customers c
JOIN orders o         ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
GROUP BY c.id , c.first_name , c.last_name , c.company , c.country_region
ORDER BY total_orders DESC
;


-- ============================================
-- Q6: Customers Who Haven't Ordered Recently
-- (Which customers haven't ordered in the last 6 months?)
-- ============================================

SELECT 
    c.id AS customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.company AS company,
    c.city AS city,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS customer_lifespan_days,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)),
            2) AS total_revenue,
    CASE
        WHEN
             MAX(o.order_date) < 
                DATE_SUB(
                    (SELECT MAX(order_date) FROM orders),INTERVAL 3 MONTH)
        THEN 'At Risk'
        WHEN MAX(o.order_date) < 
                DATE_SUB(
                    (SELECT MAX(order_date) FROM orders),INTERVAL 1 MONTH)
        THEN 'Needs Attention'
        ELSE 'Active'
    END AS churn_risk

FROM customers c
JOIN orders o         ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
GROUP BY c.id , c.first_name , c.last_name , c.company , c.city
ORDER BY last_order_date;


-- ============================================
-- Q7: Average Order Value (AOV) by Country
-- (Which countries have the highest AOV?)
-- ============================================

SELECT
    c.country_region AS country,
    COUNT(DISTINCT c.id) AS total_customers,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue,
    ROUND(AVG(order_totals.order_revenue), 2) AS avg_order_value,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / COUNT(DISTINCT c.id), 2) AS revenue_per_customer,
    RANK() OVER (ORDER BY AVG(order_totals.order_revenue) DESC) AS aov_rank
FROM customers c
JOIN orders o         ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
JOIN (
    SELECT
        o2.id AS order_id,
        SUM(od2.quantity * od2.unit_price * (1 - od2.discount)) AS order_revenue
    FROM orders o2
    JOIN order_details od2 ON o2.id = od2.order_id
    GROUP BY o2.id
) order_totals             ON o.id = order_totals.order_id
GROUP BY c.country_region
ORDER BY avg_order_value DESC;


-- ============================================
-- Q8: Customer Lifetime Value (CLV)
-- (Which customers have the highest lifetime value?)
-- ============================================

SELECT
    c.id AS customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.company AS company,
    c.city AS city,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / COUNT(DISTINCT o.id), 2) AS avg_order_value,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS lifespan_days,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / NULLIF(DATEDIFF(MAX(o.order_date), MIN(o.order_date)), 0)
          * 30, 2) AS estimated_monthly_value,
    RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC) AS clv_rank,
    CASE
        WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) >= 10000 THEN 'Platinum'
        WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) >= 5000  THEN 'Gold'
        WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) >= 2000  THEN 'Silver'
        ELSE                                                                     'Bronze'
    END AS clv_tier
FROM customers c
JOIN orders o         ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
GROUP BY c.id, c.first_name, c.last_name, c.company, c.city
ORDER BY total_revenue DESC;