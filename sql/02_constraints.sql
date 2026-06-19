-- ============================================================
-- Food Delivery Platform
-- 02_constraints.sql
-- Primary keys, foreign keys, unique constraints, and checks
-- Oracle 11g XE compatible
-- ============================================================

ALTER TABLE app_user ADD CONSTRAINT pk_app_user PRIMARY KEY (user_id);
ALTER TABLE app_user ADD CONSTRAINT uq_app_user_email UNIQUE (email);
ALTER TABLE app_user ADD CONSTRAINT uq_app_user_phone UNIQUE (phone);
ALTER TABLE app_user ADD CONSTRAINT ck_app_user_type
    CHECK (user_type IN ('CUSTOMER', 'OWNER', 'ADMIN'));
ALTER TABLE app_user ADD CONSTRAINT ck_app_user_status
    CHECK (status IN ('ACTIVE', 'BLOCKED', 'DELETED'));

ALTER TABLE delivery_zone ADD CONSTRAINT pk_delivery_zone PRIMARY KEY (zone_id);
ALTER TABLE delivery_zone ADD CONSTRAINT uq_delivery_zone_name UNIQUE (zone_name);
ALTER TABLE delivery_zone ADD CONSTRAINT ck_zone_fee CHECK (base_delivery_fee >= 0);
ALTER TABLE delivery_zone ADD CONSTRAINT ck_zone_surge CHECK (surge_multiplier >= 1);
ALTER TABLE delivery_zone ADD CONSTRAINT ck_zone_minutes CHECK (max_delivery_minutes BETWEEN 10 AND 120);

ALTER TABLE customer ADD CONSTRAINT pk_customer PRIMARY KEY (customer_id);
ALTER TABLE customer ADD CONSTRAINT fk_customer_user
    FOREIGN KEY (customer_id) REFERENCES app_user(user_id) ON DELETE CASCADE;
ALTER TABLE customer ADD CONSTRAINT fk_customer_zone
    FOREIGN KEY (default_zone_id) REFERENCES delivery_zone(zone_id) ON DELETE SET NULL;
ALTER TABLE customer ADD CONSTRAINT ck_customer_points CHECK (loyalty_points >= 0);
ALTER TABLE customer ADD CONSTRAINT ck_customer_level
    CHECK (membership_level IN ('BRONZE', 'SILVER', 'GOLD', 'PLATINUM'));

ALTER TABLE restaurant_owner ADD CONSTRAINT pk_rest_owner PRIMARY KEY (owner_id);
ALTER TABLE restaurant_owner ADD CONSTRAINT fk_rest_owner_user
    FOREIGN KEY (owner_id) REFERENCES app_user(user_id) ON DELETE CASCADE;
ALTER TABLE restaurant_owner ADD CONSTRAINT uq_rest_owner_license UNIQUE (business_license_no);

ALTER TABLE restaurant ADD CONSTRAINT pk_restaurant PRIMARY KEY (restaurant_id);
ALTER TABLE restaurant ADD CONSTRAINT fk_restaurant_owner
    FOREIGN KEY (owner_id) REFERENCES restaurant_owner(owner_id) ON DELETE CASCADE;
ALTER TABLE restaurant ADD CONSTRAINT fk_restaurant_zone
    FOREIGN KEY (zone_id) REFERENCES delivery_zone(zone_id) ON DELETE CASCADE;
ALTER TABLE restaurant ADD CONSTRAINT ck_rest_prep CHECK (avg_prep_minutes BETWEEN 5 AND 90);
ALTER TABLE restaurant ADD CONSTRAINT ck_rest_active CHECK (is_active IN (0, 1));
ALTER TABLE restaurant ADD CONSTRAINT ck_rest_rating CHECK (rating_cache BETWEEN 0 AND 5);

ALTER TABLE menu_category ADD CONSTRAINT pk_menu_category PRIMARY KEY (category_id);
ALTER TABLE menu_category ADD CONSTRAINT uq_menu_category_name UNIQUE (category_name);

ALTER TABLE menu_item ADD CONSTRAINT pk_menu_item PRIMARY KEY (item_id);
ALTER TABLE menu_item ADD CONSTRAINT fk_item_restaurant
    FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id) ON DELETE CASCADE;
ALTER TABLE menu_item ADD CONSTRAINT fk_item_category
    FOREIGN KEY (category_id) REFERENCES menu_category(category_id) ON DELETE SET NULL;
ALTER TABLE menu_item ADD CONSTRAINT ck_item_price CHECK (price > 0);
ALTER TABLE menu_item ADD CONSTRAINT ck_item_prep CHECK (prep_minutes BETWEEN 1 AND 90);
ALTER TABLE menu_item ADD CONSTRAINT ck_item_veg CHECK (is_veg IN (0, 1));
ALTER TABLE menu_item ADD CONSTRAINT ck_item_spice
    CHECK (spice_level IN ('NONE', 'MILD', 'MEDIUM', 'HOT', 'EXTREME'));
ALTER TABLE menu_item ADD CONSTRAINT ck_item_available CHECK (is_available IN (0, 1));

ALTER TABLE rider ADD CONSTRAINT pk_rider PRIMARY KEY (rider_id);
ALTER TABLE rider ADD CONSTRAINT uq_rider_phone UNIQUE (phone);
ALTER TABLE rider ADD CONSTRAINT fk_rider_zone
    FOREIGN KEY (zone_id) REFERENCES delivery_zone(zone_id) ON DELETE SET NULL;
ALTER TABLE rider ADD CONSTRAINT ck_rider_vehicle
    CHECK (vehicle_type IN ('BIKE', 'CAR', 'CYCLE'));
ALTER TABLE rider ADD CONSTRAINT ck_rider_rating CHECK (rating_cache BETWEEN 0 AND 5);
ALTER TABLE rider ADD CONSTRAINT ck_rider_status
    CHECK (current_status IN ('AVAILABLE', 'BUSY', 'OFFLINE', 'SUSPENDED'));

ALTER TABLE customer_order ADD CONSTRAINT pk_customer_order PRIMARY KEY (order_id);
ALTER TABLE customer_order ADD CONSTRAINT fk_order_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE;
ALTER TABLE customer_order ADD CONSTRAINT fk_order_restaurant
    FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id) ON DELETE CASCADE;
ALTER TABLE customer_order ADD CONSTRAINT fk_order_rider
    FOREIGN KEY (rider_id) REFERENCES rider(rider_id) ON DELETE SET NULL;
ALTER TABLE customer_order ADD CONSTRAINT fk_order_zone
    FOREIGN KEY (delivery_zone_id) REFERENCES delivery_zone(zone_id) ON DELETE SET NULL;
ALTER TABLE customer_order ADD CONSTRAINT ck_order_status
    CHECK (order_status IN ('PENDING', 'ACCEPTED', 'PREPARING', 'PICKED_UP', 'DELIVERED', 'CANCELLED'));
ALTER TABLE customer_order ADD CONSTRAINT ck_order_pay_status
    CHECK (payment_status IN ('UNPAID', 'PAID', 'REFUNDED', 'FAILED'));
ALTER TABLE customer_order ADD CONSTRAINT ck_order_amounts
    CHECK (subtotal_amount >= 0 AND delivery_fee >= 0 AND discount_amount >= 0 AND total_amount >= 0);
ALTER TABLE customer_order ADD CONSTRAINT ck_order_promised
    CHECK (promised_minutes BETWEEN 10 AND 180);

ALTER TABLE order_item ADD CONSTRAINT pk_order_item PRIMARY KEY (order_id, item_id);
ALTER TABLE order_item ADD CONSTRAINT fk_order_item_order
    FOREIGN KEY (order_id) REFERENCES customer_order(order_id) ON DELETE CASCADE;
ALTER TABLE order_item ADD CONSTRAINT fk_order_item_menu
    FOREIGN KEY (item_id) REFERENCES menu_item(item_id) ON DELETE CASCADE;
ALTER TABLE order_item ADD CONSTRAINT ck_order_item_qty CHECK (quantity BETWEEN 1 AND 20);
ALTER TABLE order_item ADD CONSTRAINT ck_order_item_price CHECK (unit_price > 0);

ALTER TABLE payment ADD CONSTRAINT pk_payment PRIMARY KEY (payment_id);
ALTER TABLE payment ADD CONSTRAINT fk_payment_order
    FOREIGN KEY (order_id) REFERENCES customer_order(order_id) ON DELETE CASCADE;
ALTER TABLE payment ADD CONSTRAINT uq_payment_order UNIQUE (order_id);
ALTER TABLE payment ADD CONSTRAINT uq_payment_ref UNIQUE (transaction_ref);
ALTER TABLE payment ADD CONSTRAINT ck_payment_method
    CHECK (payment_method IN ('CASH', 'CARD', 'WALLET', 'EASYPAISA'));
ALTER TABLE payment ADD CONSTRAINT ck_payment_status
    CHECK (payment_status IN ('PENDING', 'PAID', 'REFUNDED', 'FAILED'));
ALTER TABLE payment ADD CONSTRAINT ck_payment_amount CHECK (amount_paid >= 0);

ALTER TABLE coupon ADD CONSTRAINT pk_coupon PRIMARY KEY (coupon_id);
ALTER TABLE coupon ADD CONSTRAINT uq_coupon_code UNIQUE (coupon_code);
ALTER TABLE coupon ADD CONSTRAINT ck_coupon_disc_type
    CHECK (discount_type IN ('PERCENT', 'FLAT'));
ALTER TABLE coupon ADD CONSTRAINT ck_coupon_value CHECK (discount_value > 0);
ALTER TABLE coupon ADD CONSTRAINT ck_coupon_amounts
    CHECK (min_order_amount >= 0 AND max_uses > 0);
ALTER TABLE coupon ADD CONSTRAINT ck_coupon_dates CHECK (end_date >= start_date);
ALTER TABLE coupon ADD CONSTRAINT ck_coupon_active CHECK (active_flag IN (0, 1));

ALTER TABLE order_coupon ADD CONSTRAINT pk_order_coupon PRIMARY KEY (order_id, coupon_id);
ALTER TABLE order_coupon ADD CONSTRAINT fk_oc_order
    FOREIGN KEY (order_id) REFERENCES customer_order(order_id) ON DELETE CASCADE;
ALTER TABLE order_coupon ADD CONSTRAINT fk_oc_coupon
    FOREIGN KEY (coupon_id) REFERENCES coupon(coupon_id) ON DELETE CASCADE;
ALTER TABLE order_coupon ADD CONSTRAINT ck_oc_discount CHECK (discount_applied >= 0);

ALTER TABLE rating ADD CONSTRAINT pk_rating PRIMARY KEY (rating_id);
ALTER TABLE rating ADD CONSTRAINT fk_rating_order
    FOREIGN KEY (order_id) REFERENCES customer_order(order_id) ON DELETE CASCADE;
ALTER TABLE rating ADD CONSTRAINT fk_rating_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE;
ALTER TABLE rating ADD CONSTRAINT fk_rating_restaurant
    FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id) ON DELETE CASCADE;
ALTER TABLE rating ADD CONSTRAINT fk_rating_rider
    FOREIGN KEY (rider_id) REFERENCES rider(rider_id) ON DELETE SET NULL;
ALTER TABLE rating ADD CONSTRAINT ck_rating_rest_stars CHECK (restaurant_stars BETWEEN 1 AND 5);
ALTER TABLE rating ADD CONSTRAINT ck_rating_rider_stars CHECK (rider_stars BETWEEN 1 AND 5);

ALTER TABLE order_status_history ADD CONSTRAINT pk_status_history PRIMARY KEY (status_history_id);
ALTER TABLE order_status_history ADD CONSTRAINT fk_hist_order
    FOREIGN KEY (order_id) REFERENCES customer_order(order_id) ON DELETE CASCADE;
ALTER TABLE order_status_history ADD CONSTRAINT ck_hist_old_status
    CHECK (old_status IN ('PENDING', 'ACCEPTED', 'PREPARING', 'PICKED_UP', 'DELIVERED', 'CANCELLED'));
ALTER TABLE order_status_history ADD CONSTRAINT ck_hist_new_status
    CHECK (new_status IN ('PENDING', 'ACCEPTED', 'PREPARING', 'PICKED_UP', 'DELIVERED', 'CANCELLED'));

