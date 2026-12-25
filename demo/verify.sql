-- Run after demo/schema_and_data.sql in MySQL 8.0+.
-- A FAIL means the fixture has changed or setup did not complete.
-- These checks do not delete, reset or modify any data.
USE SwiggyPortfolioDemo;

SELECT 'fixture_counts' AS check_name,
       CASE WHEN (SELECT COUNT(*) FROM customers) = 8
                  AND (SELECT COUNT(*) FROM restaurants) = 6
                  AND (SELECT COUNT(*) FROM orders) = 16
                  AND (SELECT COUNT(*) FROM deliverypartners) = 4
                  AND (SELECT COUNT(*) FROM orderdelivery) = 16
                  AND (SELECT COUNT(*) FROM deliveryupdates) = 18
            THEN 'PASS' ELSE 'FAIL' END AS result;

SELECT 'completed_order_revenue' AS check_name,
       CASE WHEN SUM(total_amount) = 5700.00 THEN 'PASS' ELSE 'FAIL' END AS result
FROM orders WHERE status = 'Completed';

SELECT 'never_ordered_customers' AS check_name,
       CASE WHEN COUNT(*) = 2 AND MIN(c.customer_id) = 7 AND MAX(c.customer_id) = 8
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);

SELECT 'recent_order_window' AS check_name,
       CASE WHEN COUNT(*) = 15 AND SUM(order_id = 1013) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM orders
WHERE order_date >= (SELECT MAX(order_date) - INTERVAL 30 DAY FROM orders);

SELECT 'delivered_order_fanout_guard' AS check_name,
       CASE WHEN COUNT(*) = 7 AND COUNT(DISTINCT od.order_id) = 6
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM orderdelivery od
JOIN deliveryupdates du ON du.order_id = od.order_id
WHERE od.partner_id = 201 AND du.status = 'Delivered';

SELECT 'exactly_three_order_dates' AS check_name,
       CASE WHEN COUNT(*) = 3
                  AND MIN(customer_id) = 1
                  AND MAX(customer_id) = 4
                  AND SUM(customer_id) = 8
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(DISTINCT DATE(order_date)) = 3
) AS customers_with_three_dates;

SELECT 'restaurant_without_orders' AS check_name,
       CASE WHEN COUNT(o.order_id) = 0 AND COALESCE(SUM(o.total_amount), 0) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM restaurants r
LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id AND o.status = 'Completed'
WHERE r.restaurant_id = 106;
