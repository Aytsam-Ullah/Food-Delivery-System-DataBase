# Requirements Document

## Project Title

Food Delivery Platform

## Domain Description

The Food Delivery Platform manages online food ordering between customers, restaurants, and delivery riders. Customers can browse restaurant menus, place orders, apply coupons, make payments, track delivery status, and rate restaurants and riders. Restaurant owners manage restaurant and menu information, while delivery support staff track rider assignments, order statuses, and delivery performance across zones.

## End Users

- Customers place orders, apply coupons, make payments, track deliveries, and submit ratings.
- Restaurant owners manage restaurant details and menu items.
- Riders deliver orders within assigned delivery zones.
- Delivery support staff monitor pending, picked up, delivered, and late orders.
- Admin users manage users, zones, reports, and system-level access.

## Entity List

| Entity | Description |
| --- | --- |
| `app_user` | Superclass table for all platform users. Stores name, email, phone, type, and status. |
| `customer` | Subclass of `app_user`. Stores address, loyalty points, membership level, and default zone. |
| `restaurant_owner` | Subclass of `app_user`. Stores business license and support contact. |
| `delivery_zone` | Areas where restaurants, customers, and riders operate. |
| `restaurant` | Food business owned by a restaurant owner and assigned to a zone. |
| `menu_category` | Lookup table for item categories such as burgers, pizza, and desserts. |
| `menu_item` | Food item sold by a restaurant, including price, preparation time, and availability. |
| `rider` | Delivery person assigned to a zone with vehicle type and status. |
| `customer_order` | Main transaction table for food orders. |
| `order_item` | Junction table between orders and menu items, with quantity and unit price. |
| `payment` | Payment record for each order. |
| `coupon` | Promotional discount campaign. |
| `order_coupon` | Bridge table showing which coupons were applied to which orders. |
| `rating` | Customer feedback for restaurants and riders. |
| `order_status_history` | Audit log of order status changes. |

## Relationships

- One `app_user` can be exactly one customer or restaurant owner depending on `user_type`.
- One customer can place many customer orders.
- One restaurant owner can own many restaurants.
- One delivery zone can contain many customers, restaurants, riders, and orders.
- One restaurant can have many menu items.
- One menu category can classify many menu items.
- One order can contain many menu items, and one menu item can appear in many orders through `order_item`.
- One order can have one payment.
- One coupon can be applied to many orders, and one order can use many coupons through `order_coupon`.
- One order can receive one rating record.
- One order can have many status history records.
- One rider can deliver many orders, but each order has at most one assigned rider at a time.

## Business Rules

- Every table has a primary key.
- Customer and restaurant owner are disjoint subclasses of `app_user`.
- A customer order must belong to one customer and one restaurant.
- An order can have multiple items, but the same item cannot appear twice in the same order because `order_item` has a composite primary key.
- Order amount fields cannot be negative.
- Menu item price must be greater than zero.
- Rider status must be one of `AVAILABLE`, `BUSY`, `OFFLINE`, or `SUSPENDED`.
- Order status must be one of `PENDING`, `ACCEPTED`, `PREPARING`, `PICKED_UP`, `DELIVERED`, or `CANCELLED`.
- Payment status must be one of `PENDING`, `PAID`, `REFUNDED`, or `FAILED`.
- Ratings must be between 1 and 5.
- Coupon end date cannot be earlier than coupon start date.
- A trigger records status changes in `order_status_history`.

## Ten Business Questions

1. Which riders are currently available in a specific delivery zone?
2. What is the total paid revenue from delivered orders?
3. Which restaurants have completed more than two delivered orders?
4. Which customer placed each order and from which restaurant?
5. Which restaurants have no orders yet?
6. Which menu items are priced above the average item price?
7. Which orders are higher than the customer's average order value?
8. What is the full trail of an order from customer to restaurant to item to rider?
9. Which delivered orders were late compared with the promised delivery time?
10. Which coupons gave the highest total discount?

