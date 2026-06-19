# Food Delivery System Database Project

![Database](https://img.shields.io/badge/Database-Oracle%2011g%20XE-red)
![Language](https://img.shields.io/badge/Language-SQL%20%7C%20PL%2FSQL-blue)
![App](https://img.shields.io/badge/App-Python%20CRUD-green)

Welcome to the **Food Delivery Platform** database project! This project was built for the CL2005 Database Systems Lab manual, implementing a comprehensive relational database system for a food delivery service. The platform manages the interactions between customers, restaurant owners, delivery riders, and admin staff.

It uses Oracle 11g Express Edition compatible SQL, integrating core database concepts such as normalization, constraints, sequences, views, DCL, and PL/SQL.

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Project Structure](#-project-structure)
- [Database Schema & ERD](#-database-schema--erd)
- [Features & Concepts Used](#-features--concepts-used)
- [Setup & Execution](#-setup--execution)
- [CRUD Application](#-crud-application)

---

## 🚀 Overview

The Food Delivery Platform supports a multi-sided marketplace:
- **Customers**: Browse menus, place orders, apply coupons, make payments, and rate orders.
- **Restaurant Owners**: Manage their restaurants and menu items.
- **Riders**: Handle food delivery within assigned zones.
- **System Admins/Delivery Support**: Oversee operations, track order statuses, and manage user access.

The system is highly normalized (1NF, 2NF, 3NF) and properly tracks order history via a PL/SQL trigger.

---

## 📂 Project Structure

```text
Food_Delivery_Platform/
│
├── sql/                        # Oracle 11g SQL & PL/SQL scripts
│   ├── 01_create_tables.sql    # Table definitions
│   ├── 02_constraints.sql      # Primary keys, foreign keys, unique, check constraints
│   ├── 03_sequences.sql        # Oracle sequences for auto-incrementing IDs
│   ├── 04_indexes.sql          # Search, join, and unique indexes
│   ├── 05_insert_data.sql      # Realistic sample data population
│   ├── 06_queries.sql          # Predefined reporting queries
│   ├── 07_views.sql            # Reporting and role-specific views
│   ├── 08_dcl.sql              # User creation, grants, and revokes
│   ├── 09_plsql.sql            # PL/SQL trigger for order status history
│   └── 10_drop_all.sql         # Clean up script to drop all entities
│
├── docs/                       # Project Documentation
│   ├── requirements.md         # Detailed business requirements and questions
│   ├── erd_eerd_design.md      # ERD and EERD design guidelines
│   ├── normalization_proof.md  # Proof of 1NF, 2NF, and 3NF compliance
│   └── report_template.md      # Official report structure template
│
└── crud_app/                   # Python-based Local Web Interface
    ├── app.py                  # Core backend Python script
    ├── start_crud_app.bat      # Quick start batch file
    ├── README.md               # Local CRUD app documentation
    └── static/                 # Static web assets
```

---

## 🗄 Database Schema & ERD

The database encompasses 15 tables designed to effectively simulate real-world operations:
- **Users**: `app_user`, `customer`, `restaurant_owner`, `rider`
- **Catalog**: `restaurant`, `menu_category`, `menu_item`
- **Transactions**: `customer_order`, `order_item`, `payment`, `coupon`, `order_coupon`
- **Logs & Feedback**: `rating`, `order_status_history`
- **Geography**: `delivery_zone`

*For full details on the entities and normalization, please refer to the files in the [`docs/`](docs/) folder.*

---

## ⚡ Features & Concepts Used

- **DDL & DML**: Complete schema creation and realistic dataset insertion.
- **Data Integrity**: Extensive use of primary/foreign keys, `UNIQUE` constraints, and `CHECK` rules.
- **Performance Optimization**: Custom indexes applied on frequently queried columns.
- **Oracle Sequences**: Surrogate key generation via `SEQUENCE.NEXTVAL`.
- **Complex Queries**: Contains queries with `LEFT JOIN`, aggregation, grouping, and subqueries.
- **Views**: Specialized views for distinct user roles (e.g., customer dashboard, admin dashboard).
- **Security (DCL)**: Demonstrates granting and revoking privileges to database users.
- **PL/SQL Triggers**: An automated trigger that audits order status modifications and logs them into `order_status_history`.

---

## 🛠 Setup & Execution

### Running the Database Scripts
To initialize the database in Oracle 11g XE, execute the SQL scripts in the following order using SQL*Plus or Oracle SQL Developer:

1. *(Optional)* `10_drop_all.sql` - If you need to reset the environment.
2. `01_create_tables.sql`
3. `02_constraints.sql`
4. `03_sequences.sql`
5. `04_indexes.sql`
6. `05_insert_data.sql`
7. `06_queries.sql`
8. `07_views.sql`
9. `09_plsql.sql`
10. `08_dcl.sql` - **Note:** Run this script as `SYSTEM` or another DBA-level user since it creates new database users.

> **Oracle 11g Compatibility:** The SQL uses standard Oracle types (`VARCHAR2`, `NUMBER`, `DATE`) and does not rely on modern `IDENTITY` columns, using `SEQUENCES` instead.

---

## 💻 CRUD Application

This project includes a fully functional browser-based CRUD application to interact with the database natively using Python and `sqlplus.exe`.

### How to Run:
1. Navigate to the `crud_app/` folder.
2. Double-click the `start_crud_app.bat` script.
3. Open your browser and go to: `http://127.0.0.1:5080`
4. Log in using your Oracle username (`system` or `HR`) and password.

The CRUD application supports all `CREATE`, `READ`, `UPDATE`, and `DELETE` operations for every table in the schema.

---

*Developed as part of the Database Systems Lab (CL2005) project requirements.*
