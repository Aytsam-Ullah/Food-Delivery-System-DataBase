-- ============================================================
-- Food Delivery Platform
-- 01_create_tables.sql
-- Oracle 11g XE compatible table definitions
-- ============================================================

CREATE TABLE app_user (
    user_id NUMBER(10),
    full_name VARCHAR2(80) NOT NULL,
    email VARCHAR2(120) NOT NULL,
    phone VARCHAR2(20) NOT NULL,
    password_hash VARCHAR2(80) NOT NULL,
    user_type VARCHAR2(20) NOT NULL,
    created_at DATE DEFAULT SYSDATE NOT NULL,
    status VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL
);

CREATE TABLE delivery_zone (
    zone_id NUMBER(10),
    zone_name VARCHAR2(60) NOT NULL,
    base_delivery_fee NUMBER(7,2) DEFAULT 0 NOT NULL,
    surge_multiplier NUMBER(4,2) DEFAULT 1 NOT NULL,
    max_delivery_minutes NUMBER(3) NOT NULL
);

CREATE TABLE customer (
    customer_id NUMBER(10),
    default_zone_id NUMBER(10),
    delivery_address VARCHAR2(200) NOT NULL,
    loyalty_points NUMBER(8) DEFAULT 0 NOT NULL,
    membership_level VARCHAR2(20) DEFAULT 'BRONZE' NOT NULL
);

CREATE TABLE restaurant_owner (
    owner_id NUMBER(10),
    business_license_no VARCHAR2(40) NOT NULL,
    support_contact VARCHAR2(20) NOT NULL
);

CREATE TABLE restaurant (
    restaurant_id NUMBER(10),
    owner_id NUMBER(10) NOT NULL,
    zone_id NUMBER(10) NOT NULL,
    restaurant_name VARCHAR2(90) NOT NULL,
    cuisine_type VARCHAR2(50) NOT NULL,
    opening_time VARCHAR2(5) NOT NULL,
    closing_time VARCHAR2(5) NOT NULL,
    avg_prep_minutes NUMBER(3) NOT NULL,
    is_active NUMBER(1) DEFAULT 1 NOT NULL,
    rating_cache NUMBER(3,2) DEFAULT 0 NOT NULL
);

CREATE TABLE menu_category (
    category_id NUMBER(10),
    category_name VARCHAR2(50) NOT NULL,
    description VARCHAR2(160)
);

CREATE TABLE menu_item (
    item_id NUMBER(10),
    restaurant_id NUMBER(10) NOT NULL,
    category_id NUMBER(10),
    item_name VARCHAR2(90) NOT NULL,
    price NUMBER(8,2) NOT NULL,
    prep_minutes NUMBER(3) NOT NULL,
    is_veg NUMBER(1) DEFAULT 0 NOT NULL,
    spice_level VARCHAR2(20) DEFAULT 'MEDIUM' NOT NULL,
    is_available NUMBER(1) DEFAULT 1 NOT NULL
);

CREATE TABLE rider (
    rider_id NUMBER(10),
    full_name VARCHAR2(80) NOT NULL,
    phone VARCHAR2(20) NOT NULL,
    vehicle_type VARCHAR2(20) NOT NULL,
    zone_id NUMBER(10),
    rating_cache NUMBER(3,2) DEFAULT 0 NOT NULL,
    current_status VARCHAR2(20) DEFAULT 'AVAILABLE' NOT NULL,
    joined_on DATE DEFAULT SYSDATE NOT NULL
);

CREATE TABLE customer_order (
    order_id NUMBER(10),
    customer_id NUMBER(10) NOT NULL,
    restaurant_id NUMBER(10) NOT NULL,
    rider_id NUMBER(10),
    delivery_zone_id NUMBER(10),
    order_datetime DATE DEFAULT SYSDATE NOT NULL,
    delivery_address VARCHAR2(200) NOT NULL,
    order_status VARCHAR2(20) DEFAULT 'PENDING' NOT NULL,
    subtotal_amount NUMBER(9,2) DEFAULT 0 NOT NULL,
    delivery_fee NUMBER(8,2) DEFAULT 0 NOT NULL,
    discount_amount NUMBER(8,2) DEFAULT 0 NOT NULL,
    total_amount NUMBER(9,2) DEFAULT 0 NOT NULL,
    promised_minutes NUMBER(3) NOT NULL,
    delivered_at DATE,
    payment_status VARCHAR2(20) DEFAULT 'UNPAID' NOT NULL
);

CREATE TABLE order_item (
    order_id NUMBER(10),
    item_id NUMBER(10),
    quantity NUMBER(3) NOT NULL,
    unit_price NUMBER(8,2) NOT NULL,
    special_note VARCHAR2(160)
);

CREATE TABLE payment (
    payment_id NUMBER(10),
    order_id NUMBER(10) NOT NULL,
    payment_method VARCHAR2(20) NOT NULL,
    amount_paid NUMBER(9,2) NOT NULL,
    payment_status VARCHAR2(20) NOT NULL,
    paid_at DATE,
    transaction_ref VARCHAR2(40)
);

CREATE TABLE coupon (
    coupon_id NUMBER(10),
    coupon_code VARCHAR2(30) NOT NULL,
    description VARCHAR2(160),
    discount_type VARCHAR2(20) NOT NULL,
    discount_value NUMBER(8,2) NOT NULL,
    min_order_amount NUMBER(8,2) DEFAULT 0 NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    max_uses NUMBER(5) NOT NULL,
    active_flag NUMBER(1) DEFAULT 1 NOT NULL
);

CREATE TABLE order_coupon (
    order_id NUMBER(10),
    coupon_id NUMBER(10),
    discount_applied NUMBER(8,2) DEFAULT 0 NOT NULL
);

CREATE TABLE rating (
    rating_id NUMBER(10),
    order_id NUMBER(10) NOT NULL,
    customer_id NUMBER(10) NOT NULL,
    restaurant_id NUMBER(10) NOT NULL,
    rider_id NUMBER(10),
    restaurant_stars NUMBER(1) NOT NULL,
    rider_stars NUMBER(1),
    review_text VARCHAR2(250),
    rating_date DATE DEFAULT SYSDATE NOT NULL
);

CREATE TABLE order_status_history (
    status_history_id NUMBER(10),
    order_id NUMBER(10) NOT NULL,
    old_status VARCHAR2(20),
    new_status VARCHAR2(20) NOT NULL,
    changed_by VARCHAR2(60) NOT NULL,
    changed_at DATE DEFAULT SYSDATE NOT NULL,
    note VARCHAR2(200)
);

