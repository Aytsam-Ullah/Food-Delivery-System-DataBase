-- ============================================================
-- Food Delivery Platform
-- 06_queries.sql
-- Required query categories for CL2005 Database Systems Lab
-- Oracle 11g XE compatible SELECT statements
-- ============================================================

-- Query 1: Basic SELECT with WHERE
-- Find all active riders who are currently available in the FAST Campus Area zone.
SELECT
    r.rider_id,
    r.full_name,
    r.phone,
    r.vehicle_type,
    z.zone_name,
    r.current_status
FROM rider r
JOIN delivery_zone z ON r.zone_id = z.zone_id
WHERE z.zone_name = 'FAST Campus Area'
  AND r.current_status = 'AVAILABLE';

-- Query 2: Aggregate function
-- Show the total paid revenue and average order value for delivered orders.
SELECT
    COUNT(*) AS delivered_orders,
    SUM(total_amount) AS total_paid_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM customer_order
WHERE order_status = 'DELIVERED'
  AND payment_status = 'PAID';

-- Query 3: GROUP BY with HAVING
-- Find restaurants that have completed more than two delivered orders.
SELECT
    r.restaurant_id,
    r.restaurant_name,
    COUNT(o.order_id) AS delivered_orders,
    SUM(o.total_amount) AS delivered_revenue
FROM restaurant r
JOIN customer_order o ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'DELIVERED'
GROUP BY r.restaurant_id, r.restaurant_name
HAVING COUNT(o.order_id) > 2
ORDER BY delivered_revenue DESC;

-- Query 4: INNER JOIN using two or more tables
-- List orders with customer name, restaurant name, order status, and total amount.
SELECT
    o.order_id,
    u.full_name AS customer_name,
    r.restaurant_name,
    o.order_status,
    o.total_amount
FROM customer_order o
JOIN customer c ON o.customer_id = c.customer_id
JOIN app_user u ON c.customer_id = u.user_id
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
ORDER BY o.order_id;

-- Query 5: OUTER JOIN
-- Show all restaurants, including restaurants that currently have no orders.
SELECT
    r.restaurant_id,
    r.restaurant_name,
    COUNT(o.order_id) AS total_orders
FROM restaurant r
LEFT JOIN customer_order o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY r.restaurant_name;

-- Query 6: Non-correlated subquery
-- Find menu items priced above the average menu item price.
SELECT
    item_id,
    item_name,
    price
FROM menu_item
WHERE price > (
    SELECT AVG(price)
    FROM menu_item
)
ORDER BY price DESC;

-- Query 7: Correlated subquery
-- Find orders where the total amount is greater than that customer's average order amount.
SELECT
    o.order_id,
    o.customer_id,
    o.total_amount,
    o.order_status
FROM customer_order o
WHERE o.total_amount > (
    SELECT AVG(o2.total_amount)
    FROM customer_order o2
    WHERE o2.customer_id = o.customer_id
)
ORDER BY o.customer_id, o.total_amount DESC;

-- Query 8: Multi-table JOIN using three or more tables
-- Show full order trail: customer, restaurant, item, rider, and delivery zone.
SELECT
    o.order_id,
    u.full_name AS customer_name,
    r.restaurant_name,
    mi.item_name,
    oi.quantity,
    dr.full_name AS rider_name,
    z.zone_name,
    o.order_status
FROM customer_order o
JOIN customer c ON o.customer_id = c.customer_id
JOIN app_user u ON c.customer_id = u.user_id
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
JOIN order_item oi ON o.order_id = oi.order_id
JOIN menu_item mi ON oi.item_id = mi.item_id
LEFT JOIN rider dr ON o.rider_id = dr.rider_id
LEFT JOIN delivery_zone z ON o.delivery_zone_id = z.zone_id
ORDER BY o.order_id, mi.item_name;

-- Query 9: Delivery performance query
-- Find delivered orders that crossed their promised delivery time.
SELECT
    o.order_id,
    r.restaurant_name,
    dr.full_name AS rider_name,
    o.promised_minutes,
    ROUND((o.delivered_at - o.order_datetime) * 24 * 60, 0) AS actual_minutes
FROM customer_order o
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
LEFT JOIN rider dr ON o.rider_id = dr.rider_id
WHERE o.order_status = 'DELIVERED'
  AND o.delivered_at IS NOT NULL
  AND ((o.delivered_at - o.order_datetime) * 24 * 60) > o.promised_minutes
ORDER BY actual_minutes DESC;

-- Query 10: Coupon effectiveness query
-- Show coupon usage count and total discount given by each coupon.
SELECT
    c.coupon_code,
    c.discount_type,
    COUNT(oc.order_id) AS times_used,
    NVL(SUM(oc.discount_applied), 0) AS total_discount_given
FROM coupon c
LEFT JOIN order_coupon oc ON c.coupon_id = oc.coupon_id
GROUP BY c.coupon_code, c.discount_type
ORDER BY total_discount_given DESC;

-- Query 11: Zone demand query
-- Show order count and revenue by delivery zone.
SELECT
    z.zone_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_order_value
FROM delivery_zone z
LEFT JOIN customer_order o ON z.zone_id = o.delivery_zone_id
GROUP BY z.zone_name
ORDER BY total_orders DESC;

-- Query 12: Rating report
-- Show average restaurant and rider rating for delivered orders.
SELECT
    r.restaurant_name,
    ROUND(AVG(rt.restaurant_stars), 2) AS avg_restaurant_rating,
    ROUND(AVG(rt.rider_stars), 2) AS avg_rider_rating,
    COUNT(rt.rating_id) AS rating_count
FROM restaurant r
JOIN rating rt ON r.restaurant_id = rt.restaurant_id
GROUP BY r.restaurant_name
ORDER BY avg_restaurant_rating DESC;

