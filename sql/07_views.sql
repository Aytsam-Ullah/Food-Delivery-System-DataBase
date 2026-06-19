-- ============================================================
-- Food Delivery Platform
-- 07_views.sql
-- Meaningful reporting and role-specific views
-- Oracle 11g XE compatible
-- ============================================================

-- View 1: Summary/reporting view
-- Restaurant-wise order and revenue performance.
CREATE OR REPLACE VIEW vw_rest_sales_summary AS
SELECT
    r.restaurant_id,
    r.restaurant_name,
    r.cuisine_type,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    NVL(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.total_amount ELSE 0 END), 0) AS delivered_revenue,
    ROUND(AVG(CASE WHEN o.order_status = 'DELIVERED' THEN o.total_amount END), 2) AS avg_delivered_order_value
FROM restaurant r
LEFT JOIN customer_order o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name, r.cuisine_type;

-- View 2: Role-specific customer support view
-- Safe order tracking details without password or payment transaction data.
CREATE OR REPLACE VIEW vw_customer_order_tracking AS
SELECT
    o.order_id,
    u.full_name AS customer_name,
    u.phone AS customer_phone,
    r.restaurant_name,
    z.zone_name,
    o.order_datetime,
    o.order_status,
    o.payment_status,
    o.total_amount,
    dr.full_name AS rider_name,
    dr.phone AS rider_phone
FROM customer_order o
JOIN customer c ON o.customer_id = c.customer_id
JOIN app_user u ON c.customer_id = u.user_id
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
LEFT JOIN delivery_zone z ON o.delivery_zone_id = z.zone_id
LEFT JOIN rider dr ON o.rider_id = dr.rider_id;

-- View 3: Complex dashboard view using 3+ tables
-- Delivery operations dashboard for live order monitoring.
CREATE OR REPLACE VIEW vw_delivery_dashboard AS
SELECT
    o.order_id,
    z.zone_name,
    r.restaurant_name,
    dr.full_name AS rider_name,
    dr.current_status AS rider_status,
    o.order_status,
    o.promised_minutes,
    CASE
        WHEN o.delivered_at IS NULL THEN NULL
        ELSE ROUND((o.delivered_at - o.order_datetime) * 24 * 60, 0)
    END AS actual_delivery_minutes,
    CASE
        WHEN o.delivered_at IS NULL THEN 'IN_PROGRESS'
        WHEN ((o.delivered_at - o.order_datetime) * 24 * 60) <= o.promised_minutes THEN 'ON_TIME'
        ELSE 'LATE'
    END AS sla_status,
    o.total_amount
FROM customer_order o
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
LEFT JOIN delivery_zone z ON o.delivery_zone_id = z.zone_id
LEFT JOIN rider dr ON o.rider_id = dr.rider_id;

