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
-- Output:-
-- ============================================

order_year,total_orders,total_revenue
2006,40,68137.00