-- ============================================
-- MODULE 5: Advanced Analytics
-- Q17: Customer Revenue Ranking with Window Functions
-- (Rank customers by revenue using window functions)
-- ============================================

SELECT
    customer_summary.customer_name,
    customer_summary.company,
    customer_summary.city,
    customer_summary.total_orders,
    customer_summary.total_revenue,
    RANK()        OVER (ORDER BY customer_summary.total_revenue DESC) AS revenue_rank,
    DENSE_RANK()  OVER (ORDER BY customer_summary.total_revenue DESC) AS dense_rank,
    ROW_NUMBER()  OVER (ORDER BY customer_summary.total_revenue DESC) AS row_num,

    ROUND(customer_summary.total_revenue / SUM(customer_summary.total_revenue) OVER () * 100, 2) AS revenue_pct,
    ROUND(SUM(customer_summary.total_revenue) OVER (ORDER BY customer_summary.total_revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_revenue,
    ROUND(SUM(customer_summary.total_revenue) OVER (ORDER BY customer_summary.total_revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          / SUM(customer_summary.total_revenue) OVER () * 100, 2) AS cumulative_pct

FROM (
    SELECT
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.company AS company,
        c.city    AS city,
        COUNT(DISTINCT o.id) AS total_orders,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue
    FROM customers c
    JOIN orders o         ON c.id = o.customer_id
    JOIN order_details od ON o.id = od.order_id
    GROUP BY c.id, c.first_name, c.last_name, c.company, c.city
) customer_summary
ORDER BY revenue_rank;



-- ============================================
-- Q18: Cumulative Monthly Revenue
-- (Running total of revenue by month)
-- ============================================

SELECT
    month_summary.order_month,
    month_summary.month_name,
    month_summary.total_orders,
    month_summary.monthly_revenue,
    month_summary.avg_order_value,
    ROUND(month_summary.monthly_revenue / SUM(month_summary.monthly_revenue) OVER () * 100, 2) AS monthly_revenue_pct,
    ROUND(SUM(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2)  AS cumulative_revenue,
    ROUND(SUM(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          / SUM(month_summary.monthly_revenue)
          OVER () * 100, 2) AS cumulative_pct,
    RANK() OVER (ORDER BY month_summary.monthly_revenue DESC) AS revenue_rank

FROM (
    SELECT
        MONTH(o.order_date)     AS order_month,
        MONTHNAME(o.order_date) AS month_name,
        COUNT(DISTINCT o.id)    AS total_orders,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS monthly_revenue,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)) / COUNT(DISTINCT o.id), 2) AS avg_order_value

    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    WHERE o.order_date IS NOT NULL
    GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
) month_summary
ORDER BY order_month;


-- ============================================
-- Q19: Month-Over-Month Revenue Growth Rate
-- (Calculate MoM revenue growth using LAG())
-- ============================================

select
	month_summary.order_month,
	month_summary.month_name,
	month_summary.total_orders,
	month_summary.monthly_revenue,
    LAG(month_summary.monthly_revenue)
        OVER (ORDER BY month_summary.order_month) AS prev_month_revenue,
	ROUND(month_summary.monthly_revenue - LAG(month_summary.monthly_revenue)
          OVER (ORDER BY month_summary.order_month), 2) AS revenue_change,
    ROUND((month_summary.monthly_revenue - LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month))
          / NULLIF(LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month), 0) * 100, 2) 
          AS mom_growth_pct,
	
    CASE
        WHEN LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month) IS NULL          
        THEN 'Baseline'
        WHEN (month_summary.monthly_revenue - LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month))
             / NULLIF(LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month), 0) * 100 > 20  
		THEN 'Strong Growth'
        WHEN (month_summary.monthly_revenue - LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month))
             / NULLIF(LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month), 0) * 100 > 0 
		THEN 'Moderate Growth'
        WHEN (month_summary.monthly_revenue - LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month))
             / NULLIF(LAG(month_summary.monthly_revenue) OVER (ORDER BY month_summary.order_month), 0) * 100 > -20 
		THEN 'Moderate Decline'
        ELSE 'Sharp Decline'
    END  AS growth_classification
    
from (
SELECT
        MONTH(o.order_date)                                             AS order_month,
        MONTHNAME(o.order_date)                                         AS month_name,
        COUNT(DISTINCT o.id)                                            AS total_orders,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS monthly_revenue
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.order_date IS NOT NULL
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
) month_summary
ORDER BY order_month;


-- ============================================
-- Q20: Top Product Per Category by Revenue
-- (No LIMIT — using ROW_NUMBER + CTE)
-- ============================================

WITH product_revenue AS (
    SELECT
        p.category     AS category,
        p.product_name AS product_name,
        p.list_price   AS list_price,
        COUNT(DISTINCT od.order_id) AS times_ordered,
        SUM(od.quantity)            AS total_units,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS product_revenue,

        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)) 
            / SUM(SUM(od.quantity * od.unit_price * (1 - od.discount)))
              OVER (PARTITION BY p.category) * 100, 2) AS pct_of_category,

        ROW_NUMBER() OVER (
            PARTITION BY p.category
            ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC
        ) AS category_rank

    FROM products p
    JOIN order_details od ON p.id = od.product_id
    WHERE p.category IS NOT NULL
      AND p.category != ''
    GROUP BY p.category, p.product_name, p.list_price
),
category_totals AS (
    SELECT
        category,
        ROUND(SUM(product_revenue), 2) AS category_total,
        COUNT(*)  AS products_in_category
    FROM product_revenue
    GROUP BY category
)
SELECT
    pr.category,
    ct.products_in_category,
    pr.product_name AS top_product,
    pr.list_price,
    pr.times_ordered,
    pr.total_units,
    pr.product_revenue,
    ct.category_total,
    pr.pct_of_category AS top_product_share_pct,
    CASE
        WHEN pr.pct_of_category >= 80 THEN 'Monopoly'
        WHEN pr.pct_of_category >= 60 THEN 'Dominant'
        WHEN pr.pct_of_category >= 40 THEN 'Leading'
        ELSE                               'Competitive'
    END AS category_dominance
FROM product_revenue pr
JOIN category_totals ct ON pr.category = ct.category
WHERE pr.category_rank = 1
ORDER BY pr.product_revenue DESC;

