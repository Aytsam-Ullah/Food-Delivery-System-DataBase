# Project Report Template

## 1. Title Page

Project Name: Food Delivery Platform  
Course: CL2005 Database Systems Lab  
Tool: Oracle 11g Express Edition  
Semester: Spring 2026  
Team Members: [Name 1], [Name 2]  
Roll Numbers: [Roll No 1], [Roll No 2]

## 2. Table Of Contents

Add page numbers after formatting the final document.

## 3. Project Overview

The Food Delivery Platform is a database system for managing restaurant food orders, customers, riders, payments, coupons, ratings, and delivery tracking. The system solves the problem of organizing order placement, restaurant fulfillment, rider assignment, discount campaigns, and delivery status monitoring in one structured database.

## 4. Entity List And Descriptions

Use the entity table from `docs/requirements.md`.

## 5. ERD / EERD

Insert your ERD/EERD diagram here.

Mention:

- `app_user` is the superclass.
- `customer` and `restaurant_owner` are disjoint subclasses.
- `order_item` resolves the M:N relationship between `customer_order` and `menu_item`.
- `order_coupon` resolves the M:N relationship between `customer_order` and `coupon`.

## 6. Normalization

Use `docs/normalization_proof.md` and include:

- Unnormalized idea
- 1NF conversion
- 2NF conversion
- 3NF final tables

## 7. DDL Implementation

Explain:

- Tables are created in `01_create_tables.sql`.
- Constraints are added in `02_constraints.sql`.
- Sequences are created in `03_sequences.sql`.
- Indexes are created in `04_indexes.sql`.

Important constraints:

- Primary keys on all tables.
- Composite primary key on `order_item`.
- Composite primary key on `order_coupon`.
- Foreign keys with `ON DELETE` actions.
- Checks for status, amount, rating, and flag values.
- Unique constraints on email, phone, coupon code, transaction reference, and business license.

## 8. Sample Data

Use screenshots after running:

```sql
SELECT * FROM app_user;
SELECT * FROM restaurant;
SELECT * FROM menu_item;
SELECT * FROM customer_order;
SELECT * FROM payment;
```

Mention that the data includes realistic customers, restaurants, riders, menu items, orders, payments, coupons, and ratings.

## 9. Query Results

For each query from `06_queries.sql`, include:

- Business question
- SQL code
- Screenshot of result

Required categories covered:

- Basic `SELECT` with `WHERE`
- Aggregate function
- `GROUP BY` with `HAVING`
- Inner join
- Outer join
- Non-correlated subquery
- Correlated subquery
- Multi-table join

## 10. Views And Indexes

Views:

- `vw_rest_sales_summary`
- `vw_customer_order_tracking`
- `vw_delivery_dashboard`

Indexes:

- `idx_restaurant_zone`
- `idx_menu_item_restaurant`
- `idx_order_customer`
- `idx_order_restaurant`
- `idx_order_rider`
- `idx_order_status`
- `idx_payment_method`
- `ux_rest_name_zone`

Explain that the indexes improve common joins, filters, status searches, and restaurant duplicate checks.

## 11. DCL And Roles

Users:

- `restaurant_ops_user`
- `delivery_support_user`

Explain:

- `restaurant_ops_user` can view restaurants, manage menu items, and view restaurant sales.
- `delivery_support_user` can monitor delivery dashboards and update limited order delivery columns.
- A `REVOKE` statement removes delete permission from `restaurant_ops_user`.

## 12. PL/SQL

Trigger:

- `trg_order_status_history`

Purpose:

- Automatically insert a row into `order_status_history` whenever `customer_order.order_status` changes.

Suggested test:

```sql
UPDATE customer_order
SET order_status = 'ACCEPTED'
WHERE order_id = 7010;

COMMIT;

SELECT *
FROM order_status_history
WHERE order_id = 7010
ORDER BY status_history_id;
```

## 13. Conclusion

This project demonstrates complete database development in Oracle 11g XE, including requirements analysis, EERD design, normalization, schema creation, realistic data population, analytical queries, views, indexes, DCL security, and PL/SQL trigger automation.

Future enhancements could include live rider GPS tracking, restaurant inventory deduction, customer wallet balance management, and automated refund handling.

## 14. Contribution Table

| Member | Requirements | ERD/EERD | SQL DDL | Data and Queries | DCL and PL/SQL | Report | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Name 1] | 20% | 25% | 25% | 20% | 5% | 5% | 100% |
| [Name 2] | 20% | 25% | 20% | 25% | 5% | 5% | 100% |

