-- ============================================
-- MODULE 3: Product & Inventory Analysis
-- Q9: Top Revenue Generating Products
-- (Which products generate the most revenue?)
-- ============================================

SELECT
    p.id AS product_id,
    p.product_name AS product_name,
    p.category AS category,
    p.list_price AS list_price,
    SUM(od.quantity) AS total_units_sold,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue,

    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / SUM(SUM(od.quantity * od.unit_price * (1 - od.discount))) OVER () * 100, 2) AS revenue_pct,

    RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC) AS revenue_rank,

    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / SUM(od.quantity), 2) AS effective_price_per_unit

FROM products p
JOIN order_details od ON p.id = od.product_id
GROUP BY p.id, p.product_name, p.category, p.list_price
ORDER BY total_revenue DESC
LIMIT 10;


-- ============================================
-- Q10: Understocked Products with Reorder Risk
-- (Which products are below reorder threshold?)
-- ============================================

SELECT 
    p.id AS product_id,
    p.product_name AS product_name,
    p.category AS category,
    p.list_price,
    p.reorder_level AS reorder_level,
    p.target_level AS target_level,
    p.minimum_reorder_quantity AS min_reorder_qty,
    COALESCE(SUM(it.quantity), 0) AS current_stock,
    p.target_level - COALESCE(SUM(it.quantity), 0) AS units_needed_to_target,
    ROUND((p.target_level - COALESCE(SUM(it.quantity), 0)) * p.list_price,2) AS restock_cost_estimate,

    CASE
        WHEN COALESCE(SUM(it.quantity), 0) = 0 THEN 'Out of Stock'
        WHEN COALESCE(SUM(it.quantity), 0) <= p.reorder_level THEN 'Critical'
        WHEN COALESCE(SUM(it.quantity), 0) <= p.reorder_level * 1.5 THEN 'low'
        ELSE 'adequate'
    END AS stock_status

FROM products p
LEFT JOIN inventory_transactions it ON p.id = it.product_id AND it.transaction_type = 1
WHERE p.discontinued = 0
GROUP BY p.id , p.product_name , p.category , p.list_price , p.reorder_level , p.target_level , p.minimum_reorder_quantity
HAVING stock_status IN ('Out of Stock' , 'Critical', 'Low')
ORDER BY current_stock ASC;


-- ============================================
-- Q11: Discount Rate Analysis by Category
-- (What is the discount rate by product category?)
-- ============================================

SELECT
    p.category AS category,
    COUNT(DISTINCT od.order_id) AS total_orders,
    SUM(od.quantity) AS total_units_sold,
    ROUND(AVG(od.discount) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(od.quantity * od.unit_price), 2) AS gross_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS net_revenue,

    ROUND(SUM(od.quantity * od.unit_price) - SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) 
         AS revenue_lost_to_discount,

    ROUND((SUM(od.quantity * od.unit_price) - SUM(od.quantity * od.unit_price * (1 - od.discount)))
          / SUM(od.quantity * od.unit_price) * 100, 2) AS discount_impact_pct,

    CASE
        WHEN AVG(od.discount) = 0     THEN 'No Discount'
        WHEN AVG(od.discount) <= 0.05 THEN 'Minimal'
        WHEN AVG(od.discount) <= 0.15 THEN 'Moderate'
        ELSE                                'Heavy'
    END AS discount_tier

FROM products p
JOIN order_details od ON p.id = od.product_id
WHERE p.category IS NOT NULL
  AND p.category != ''
GROUP BY p.category
ORDER BY avg_discount_pct DESC;



-- =================================================
-- Q12: Discontinued Products Still Being Ordered
-- (Which discontinued products were still ordered?)
-- =================================================


SELECT
    p.id AS product_id,
    p.product_name AS product_name,
    p.category AS category,
    p.list_price AS list_price,
    p.discontinued AS is_discontinued,
    COUNT(DISTINCT od.order_id) AS times_ordered,
    SUM(od.quantity) AS total_units_ordered,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS revenue_generated,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS active_ordering_days,

    CASE
        WHEN COUNT(DISTINCT od.order_id) >= 3 THEN 'High Risk'
        WHEN COUNT(DISTINCT od.order_id)  = 2 THEN 'Medium Risk'
        ELSE                                       'Low Risk'
    END AS operational_risk

FROM products p
JOIN order_details od ON p.id = od.product_id
JOIN orders o         ON od.order_id = o.id
WHERE p.discontinued = 1
GROUP BY p.id, p.product_name, p.category, p.list_price, p.discontinued
ORDER BY times_ordered DESC, revenue_generated DESC;

