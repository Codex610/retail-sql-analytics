-- ============================================
-- MODULE 4: Operational Efficiency
-- Q13: Average Shipping Delay Analysis
-- (What is the average shipping delay by month and order size?)
-- ============================================

SELECT
    MONTH(o.order_date)     AS order_month,
    MONTHNAME(o.order_date) AS month_name,
    COUNT(DISTINCT o.id)    AS total_orders,
    ROUND(AVG(DATEDIFF(o.shipped_date, o.order_date)), 1) AS avg_shipping_days,
    MIN(DATEDIFF(o.shipped_date, o.order_date)) AS min_shipping_days,
    MAX(DATEDIFF(o.shipped_date, o.order_date)) AS max_shipping_days,

    SUM(CASE WHEN DATEDIFF(o.shipped_date, o.order_date) > 7
             THEN 1 ELSE 0 END) AS late_shipments,

    ROUND(SUM(CASE WHEN DATEDIFF(o.shipped_date, o.order_date) > 7
             THEN 1 ELSE 0 END)
          / COUNT(DISTINCT o.id) * 100, 2) AS late_shipment_pct,
    CASE
        WHEN AVG(DATEDIFF(o.shipped_date, o.order_date)) <= 3   THEN 'Fast'
        WHEN AVG(DATEDIFF(o.shipped_date, o.order_date)) <= 7   THEN 'Normal'
        ELSE                                                         'Slow'
    END AS shipping_performance

FROM orders o
WHERE o.shipped_date IS NOT NULL
  AND o.order_date IS NOT NULL
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
ORDER BY order_month;


-- ============================================
-- Q14: Employee Performance on High-Value Orders
-- (Which employees processed the most high-value orders?)
-- ============================================

SELECT
    e.id                                    AS employee_id,
    CONCAT(e.first_name, ' ', e.last_name)  AS employee_name,
    e.job_title                             AS job_title,
    COUNT(DISTINCT o.id)                    AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue,
    ROUND(AVG(od.quantity * od.unit_price * (1 - od.discount)), 2) AS avg_line_value,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / COUNT(DISTINCT o.id), 2) AS avg_order_value,

    COUNT(DISTINCT 
          CASE 
            WHEN
                (SELECT SUM(od2.quantity * od2.unit_price * (1 - od2.discount))
                FROM order_details od2
                WHERE od2.order_id = o.id) > 2000
            THEN o.id 
          END)  AS high_value_orders,

    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount))
          / SUM(SUM(od.quantity * od.unit_price * (1 - od.discount))) OVER () * 100, 2) AS revenue_share_pct,

    RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC) AS performance_rank
FROM employees e
JOIN orders o         ON e.id = o.employee_id
JOIN order_details od ON o.id = od.order_id
GROUP BY e.id, e.first_name, e.last_name, e.job_title
HAVING total_orders > 0
ORDER BY total_revenue DESC;


-- ============================================
-- Q15: Late Shipment Percentage Analysis   
-- ============================================

SELECT
    order_size_bucket,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN shipping_days > 7  THEN 1 ELSE 0 END) AS late_orders,
    SUM(CASE WHEN shipping_days <= 7 AND shipping_days >= 0  THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN shipping_days = 0  THEN 1 ELSE 0 END) AS same_day_orders,
    ROUND(SUM(CASE WHEN shipping_days > 7  THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS late_pct,
    ROUND(AVG(shipping_days), 1) AS avg_shipping_days,
    ROUND(AVG(order_revenue), 2) AS avg_order_revenue

FROM (
    SELECT
        o.id AS order_id,
        DATEDIFF(o.shipped_date, o.order_date) AS shipping_days,
        ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS order_revenue,
        CASE
            WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) < 500   THEN '1. Small (<$500)'
            WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) < 1000  THEN '2. Medium ($500-$999)'
            WHEN SUM(od.quantity * od.unit_price * (1 - od.discount)) < 2000  THEN '3. Large ($1000-$1999)'
            ELSE                                                                   '4. Enterprise (>$2000)'
        END AS order_size_bucket

    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    WHERE o.shipped_date IS NOT NULL
      AND o.order_date  IS NOT NULL
    GROUP BY o.id, o.order_date, o.shipped_date
) order_summary
GROUP BY order_size_bucket
ORDER BY order_size_bucket;


-- ============================================
-- Q16: Shipping Cost Analysis by Region
-- (Which regions have the highest freight costs?)
-- ============================================

SELECT
    o.ship_country_region AS country,
    o.ship_state_province AS state,
    COUNT(DISTINCT o.id)  AS total_orders,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)), 2) AS total_revenue,
    ROUND(SUM(o.shipping_fee), 2) AS total_freight,
    ROUND(AVG(o.shipping_fee), 2) AS avg_freight_per_order,
    ROUND(SUM(o.shipping_fee)  / SUM(od.quantity * od.unit_price * (1 - od.discount))* 100, 2) AS freight_to_revenue_pct,
    ROUND(SUM(od.quantity * od.unit_price * (1 - od.discount)) - SUM(o.shipping_fee), 2) AS net_revenue_after_freight,
    RANK() OVER (ORDER BY SUM(o.shipping_fee) DESC) AS freight_cost_rank,

    CASE
        WHEN SUM(o.shipping_fee) / SUM(od.quantity * od.unit_price * (1 - od.discount)) * 100 > 10  THEN 'High Cost'
        WHEN SUM(o.shipping_fee) / SUM(od.quantity * od.unit_price * (1 - od.discount)) * 100 > 5   THEN 'Moderate Cost'
        ELSE                                                                                             'Efficient'
    END AS freight_efficiency

FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.ship_country_region IS NOT NULL
  AND o.ship_country_region != ''
  AND o.shipping_fee IS NOT NULL
GROUP BY o.ship_country_region, o.ship_state_province
HAVING total_orders > 0
ORDER BY total_freight DESC;