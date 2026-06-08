-- ============================================
-- MODULE 1: Revenue Analysis
-- Q1: Total Revenue Per Year
-- (What is the total revenue generated each year, and how is the business trending over time?)
-- ============================================

SELECT
    YEAR(o.order_date) AS order_year,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.order_date IS NOT NULL
GROUP BY YEAR(o.order_date)
ORDER BY order_year;


-- ============================================
-- Q2: Monthly Revenue Trend
-- (Which months consistently generate the highest revenue?)
-- ============================================

SELECT
    MONTH(o.order_date) AS order_month,
    MONTHNAME(o.order_date) AS month_name,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS monthly_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)) 
          / SUM(SUM(od.quantity * od.unit_price * (1 - od.discount))) 
          OVER () * 100, 2) AS revenue_pct
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.order_date IS NOT NULL
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
ORDER BY order_month;


-- ============================================
-- Q3: Revenue Contribution by Product Category
-- (What is the revenue contribution % of each category?)
-- ============================================

SELECT
    p.category                                                       AS category,
    COUNT(DISTINCT o.id)                                             AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2)  AS category_revenue,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / SUM(SUM(od.quantity * od.unit_price * (1 - od.discount)))
          OVER () * 100, 2)                                          AS revenue_pct,
    RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC) AS revenue_rank
FROM orders o
JOIN order_details od ON o.id = od.order_id
JOIN products p      ON od.product_id = p.id
WHERE p.category IS NOT NULL
  AND p.category != ''
GROUP BY p.category
ORDER BY category_revenue DESC;