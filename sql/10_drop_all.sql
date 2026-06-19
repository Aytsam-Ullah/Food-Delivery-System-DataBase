-- ============================================================
-- Food Delivery Platform
-- 10_drop_all.sql
-- Clean re-run helper for Oracle 11g XE
-- Run this before 01_create_tables.sql when you want a fresh schema.
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TRIGGER trg_order_status_history';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -4080 THEN
            RAISE;
        END IF;
END;
/

DECLARE
    TYPE name_list IS TABLE OF VARCHAR2(30);
    v_names name_list := name_list(
        'VW_DELIVERY_DASHBOARD',
        'VW_CUSTOMER_ORDER_TRACKING',
        'VW_REST_SALES_SUMMARY'
    );
BEGIN
    FOR i IN 1 .. v_names.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP VIEW ' || v_names(i);
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE != -942 THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
/

DECLARE
    TYPE name_list IS TABLE OF VARCHAR2(30);
    v_names name_list := name_list(
        'ORDER_STATUS_HISTORY',
        'RATING',
        'ORDER_COUPON',
        'COUPON',
        'PAYMENT',
        'ORDER_ITEM',
        'CUSTOMER_ORDER',
        'RIDER',
        'MENU_ITEM',
        'MENU_CATEGORY',
        'RESTAURANT',
        'RESTAURANT_OWNER',
        'CUSTOMER',
        'DELIVERY_ZONE',
        'APP_USER'
    );
BEGIN
    FOR i IN 1 .. v_names.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE ' || v_names(i) || ' CASCADE CONSTRAINTS';
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE != -942 THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
/

DECLARE
    TYPE name_list IS TABLE OF VARCHAR2(30);
    v_names name_list := name_list(
        'STATUS_HISTORY_SEQ',
        'RATING_SEQ',
        'PAYMENT_SEQ',
        'CUSTOMER_ORDER_SEQ',
        'COUPON_SEQ',
        'RIDER_SEQ',
        'MENU_ITEM_SEQ',
        'RESTAURANT_SEQ',
        'MENU_CATEGORY_SEQ',
        'DELIVERY_ZONE_SEQ',
        'APP_USER_SEQ'
    );
BEGIN
    FOR i IN 1 .. v_names.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP SEQUENCE ' || v_names(i);
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE != -2289 THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
/

COMMIT;
