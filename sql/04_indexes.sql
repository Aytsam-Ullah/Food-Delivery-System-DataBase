-- ============================================================
-- Food Delivery Platform
-- 04_indexes.sql
-- Search, join, and unique indexes
-- Oracle 11g XE compatible
-- ============================================================

CREATE INDEX idx_restaurant_zone ON restaurant(zone_id);
CREATE INDEX idx_menu_item_restaurant ON menu_item(restaurant_id);
CREATE INDEX idx_order_customer ON customer_order(customer_id);
CREATE INDEX idx_order_restaurant ON customer_order(restaurant_id);
CREATE INDEX idx_order_rider ON customer_order(rider_id);
CREATE INDEX idx_order_status ON customer_order(order_status);
CREATE INDEX idx_payment_method ON payment(payment_method);

-- Unique index in addition to primary-key indexes.
-- Optimizes duplicate checks when an owner registers a restaurant in a zone.
CREATE UNIQUE INDEX ux_rest_name_zone ON restaurant(zone_id, restaurant_name);

