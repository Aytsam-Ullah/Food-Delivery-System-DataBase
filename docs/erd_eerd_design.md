# ERD and EERD Design Guide

Use this document to draw the ERD/EERD in draw.io, Lucidchart, or by hand.

## Main Entities And Primary Keys

- `app_user` - `user_id`
- `customer` - `customer_id`
- `restaurant_owner` - `owner_id`
- `delivery_zone` - `zone_id`
- `restaurant` - `restaurant_id`
- `menu_category` - `category_id`
- `menu_item` - `item_id`
- `rider` - `rider_id`
- `customer_order` - `order_id`
- `order_item` - composite key: `order_id`, `item_id`
- `payment` - `payment_id`
- `coupon` - `coupon_id`
- `order_coupon` - composite key: `order_id`, `coupon_id`
- `rating` - `rating_id`
- `order_status_history` - `status_history_id`

## EERD Specialization

Use `app_user` as the superclass.

Subclasses:

- `customer`
- `restaurant_owner`

Constraint:

- Disjoint specialization: one user cannot be both a customer and a restaurant owner.
- Partial specialization: an admin user exists in `app_user` but does not have a matching row in `customer` or `restaurant_owner`.

Draw this as an ISA relationship:

```text
app_user
   ISA
   |-- customer
   |-- restaurant_owner
```

## Cardinalities

| Relationship | Cardinality | Notes |
| --- | --- | --- |
| `app_user` to `customer` | 1:0 or 1 | Customer is a subclass row. |
| `app_user` to `restaurant_owner` | 1:0 or 1 | Restaurant owner is a subclass row. |
| `delivery_zone` to `customer` | 1:N | A customer has one default zone. |
| `restaurant_owner` to `restaurant` | 1:N | One owner can own many restaurants. |
| `delivery_zone` to `restaurant` | 1:N | One zone can contain many restaurants. |
| `restaurant` to `menu_item` | 1:N | One restaurant sells many menu items. |
| `menu_category` to `menu_item` | 1:N | One category has many menu items. |
| `customer` to `customer_order` | 1:N | One customer can place many orders. |
| `restaurant` to `customer_order` | 1:N | One restaurant receives many orders. |
| `rider` to `customer_order` | 1:N | One rider can deliver many orders. |
| `customer_order` to `menu_item` | M:N | Resolved through `order_item`. |
| `customer_order` to `payment` | 1:1 | One order has one payment record. |
| `customer_order` to `coupon` | M:N | Resolved through `order_coupon`. |
| `customer_order` to `rating` | 1:0 or 1 | Only completed orders usually receive ratings. |
| `customer_order` to `order_status_history` | 1:N | One order can have many status changes. |

## Participation Constraints

- `customer_order` has total participation in `customer` and `restaurant`.
- `menu_item` has total participation in `restaurant`.
- `order_item` has total participation in `customer_order` and `menu_item`.
- `payment` has total participation in `customer_order`.
- `rating` has partial participation in `customer_order` because not every order is rated.
- `rider` participation in `customer_order` is partial because a pending order may not yet have a rider.

## Text ERD Sketch

```text
delivery_zone 1 ----- N customer
delivery_zone 1 ----- N restaurant
delivery_zone 1 ----- N rider

app_user 1 ----- 0/1 customer
app_user 1 ----- 0/1 restaurant_owner

restaurant_owner 1 ----- N restaurant
restaurant 1 ----- N menu_item
menu_category 1 ----- N menu_item

customer 1 ----- N customer_order
restaurant 1 ----- N customer_order
rider 1 ----- N customer_order

customer_order N ----- M menu_item
          resolved by order_item(order_id, item_id)

customer_order N ----- M coupon
          resolved by order_coupon(order_id, coupon_id)

customer_order 1 ----- 1 payment
customer_order 1 ----- 0/1 rating
customer_order 1 ----- N order_status_history
```

