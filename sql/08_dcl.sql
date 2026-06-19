-- ============================================================
-- Food Delivery Platform
-- 08_dcl.sql
-- Data Control Language for role-based access
-- Oracle 11g XE compatible
--
-- Important:
-- Run this script as SYSTEM or another DBA-level account.
-- If users already exist, drop them manually first:
-- DROP USER restaurant_ops_user CASCADE;
-- DROP USER delivery_support_user CASCADE;
-- ============================================================

CREATE USER restaurant_ops_user IDENTIFIED BY rest_ops_123;
CREATE USER delivery_support_user IDENTIFIED BY delivery_123;

GRANT CONNECT TO restaurant_ops_user;
GRANT CONNECT TO delivery_support_user;

-- Restaurant operations user:
-- Can maintain restaurant menu data and view restaurant sales summaries.
GRANT SELECT ON restaurant TO restaurant_ops_user;
GRANT SELECT, INSERT, UPDATE ON menu_item TO restaurant_ops_user;
GRANT SELECT ON menu_category TO restaurant_ops_user;
GRANT SELECT ON customer_order TO restaurant_ops_user;
GRANT SELECT ON order_item TO restaurant_ops_user;
GRANT SELECT ON vw_rest_sales_summary TO restaurant_ops_user;

-- Delivery support user:
-- Can monitor delivery operations and update limited delivery-related columns.
GRANT SELECT ON vw_delivery_dashboard TO delivery_support_user;
GRANT SELECT ON vw_customer_order_tracking TO delivery_support_user;
GRANT SELECT ON rider TO delivery_support_user;
GRANT SELECT ON customer_order TO delivery_support_user;
GRANT UPDATE (rider_id, order_status, delivered_at) ON customer_order TO delivery_support_user;
GRANT INSERT ON order_status_history TO delivery_support_user;

-- Revoke demonstration:
-- Give and remove a risky permission to show privilege removal.
GRANT DELETE ON menu_item TO restaurant_ops_user;
REVOKE DELETE ON menu_item FROM restaurant_ops_user;

COMMIT;

-- Suggested DCL test commands for screenshots:
-- CONNECT restaurant_ops_user/rest_ops_123;
-- SELECT * FROM <project_schema>.vw_rest_sales_summary;
-- DELETE FROM <project_schema>.menu_item WHERE item_id = 401;
--
-- CONNECT delivery_support_user/delivery_123;
-- SELECT * FROM <project_schema>.vw_delivery_dashboard;
-- UPDATE <project_schema>.customer_order
-- SET order_status = 'PICKED_UP'
-- WHERE order_id = 7010;

