# Normalization Proof

## Starting Unnormalized Idea

A single food delivery order record might originally contain customer details, restaurant details, rider details, multiple item names, item prices, coupon details, payment details, and rating details in one wide table.

Example unnormalized row:

```text
order_id, customer_name, customer_phone, restaurant_name, owner_name,
zone_name, rider_name, item1_name, item1_price, item2_name, item2_price,
coupon_code, payment_method, rating
```

This design has repeating groups, duplicated restaurant and customer data, and update anomalies.

## First Normal Form

1NF requires atomic values and no repeating item groups.

Changes made:

- Moved repeated order items into `order_item`.
- Stored each menu item once in `menu_item`.
- Stored each order as one row in `customer_order`.
- Stored coupon usage in `order_coupon` instead of repeating coupon fields in `customer_order`.

Result:

- Every column contains one value.
- Every row is uniquely identifiable.
- Repeating groups are removed.

## Second Normal Form

2NF requires 1NF and no partial dependency on part of a composite key.

Composite-key tables:

- `order_item(order_id, item_id)`
- `order_coupon(order_id, coupon_id)`

Fixes:

- `menu_item.item_name` and `menu_item.price` are not stored as permanent attributes in `order_item`.
- `coupon.coupon_code` and coupon rules are not stored in `order_coupon`.
- `order_item` stores only facts about that specific item inside that specific order: quantity, unit price, and special note.
- `order_coupon` stores only the discount applied for that coupon on that order.

Result:

- Non-key columns depend on the full composite key.
- Partial dependencies are removed.

## Third Normal Form

3NF requires 2NF and no transitive dependency.

Fixes:

- Customer name, email, and phone are stored in `app_user`, not in `customer_order`.
- Restaurant name and cuisine type are stored in `restaurant`, not in `customer_order`.
- Zone name and delivery fee rules are stored in `delivery_zone`, not repeatedly in orders.
- Menu category names are stored in `menu_category`, not repeatedly in `menu_item`.
- Payment details are stored in `payment`, not mixed into `customer_order`.
- Rating details are stored in `rating`, not mixed into `customer_order`.

Result:

- Every non-key attribute depends on the key, the whole key, and nothing but the key.
- The schema avoids insert, update, and delete anomalies.

## Final 3NF Tables

- `app_user(user_id, full_name, email, phone, password_hash, user_type, created_at, status)`
- `customer(customer_id, default_zone_id, delivery_address, loyalty_points, membership_level)`
- `restaurant_owner(owner_id, business_license_no, support_contact)`
- `delivery_zone(zone_id, zone_name, base_delivery_fee, surge_multiplier, max_delivery_minutes)`
- `restaurant(restaurant_id, owner_id, zone_id, restaurant_name, cuisine_type, opening_time, closing_time, avg_prep_minutes, is_active, rating_cache)`
- `menu_category(category_id, category_name, description)`
- `menu_item(item_id, restaurant_id, category_id, item_name, price, prep_minutes, is_veg, spice_level, is_available)`
- `rider(rider_id, full_name, phone, vehicle_type, zone_id, rating_cache, current_status, joined_on)`
- `customer_order(order_id, customer_id, restaurant_id, rider_id, delivery_zone_id, order_datetime, delivery_address, order_status, subtotal_amount, delivery_fee, discount_amount, total_amount, promised_minutes, delivered_at, payment_status)`
- `order_item(order_id, item_id, quantity, unit_price, special_note)`
- `payment(payment_id, order_id, payment_method, amount_paid, payment_status, paid_at, transaction_ref)`
- `coupon(coupon_id, coupon_code, description, discount_type, discount_value, min_order_amount, start_date, end_date, max_uses, active_flag)`
- `order_coupon(order_id, coupon_id, discount_applied)`
- `rating(rating_id, order_id, customer_id, restaurant_id, rider_id, restaurant_stars, rider_stars, review_text, rating_date)`
- `order_status_history(status_history_id, order_id, old_status, new_status, changed_by, changed_at, note)`

