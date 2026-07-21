-- ==========================================================================
-- 01_tables.sql
-- Pharmacy Management System - Phase 2: Table Creation
-- Description: DROP existing objects and CREATE all tables with inline
--              constraints (PK, UNIQUE, CHECK, DEFAULT, NOT NULL).
--              Foreign Keys are added separately in 02_foreign_keys.sql.
-- Run Order:   1st
-- ==========================================================================

-- ==========================================
-- SECTION 1: DROP ALL EXISTING OBJECTS
-- ==========================================
-- Drop in reverse dependency order to avoid FK violations.
-- Using anonymous blocks so the script runs cleanly even on a fresh schema.

-- Drop Views
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_medicine_stock';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_expired_medicines';      EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_low_stock_alert';        EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_expiring_soon';          EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_daily_sales_report';     EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_sales_billing_details';  EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW vw_supplier_medicines';     EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- Drop Tables (child tables first)
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Billing       CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Sales         CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Medicine      CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Customer      CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Supplier      CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE User_Login    CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- Drop Sequences
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_supplier_id'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_customer_id'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_medicine_id'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_sale_id';     EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE seq_bill_id';     EXCEPTION WHEN OTHERS THEN NULL; END;
/


-- ==========================================
-- SECTION 2: CREATE TABLE STATEMENTS
-- ==========================================
-- All tables are normalized to Third Normal Form (3NF).
-- Inline constraints: PRIMARY KEY, UNIQUE, CHECK, DEFAULT, NOT NULL.
-- Foreign Key constraints are deferred to 02_foreign_keys.sql.


-- 1. User_Login
-- Purpose: Stores pharmacy staff credentials for secure login.
CREATE TABLE User_Login (
    Username     VARCHAR2(50)   CONSTRAINT pk_user_login PRIMARY KEY,
    Password     VARCHAR2(255)  NOT NULL,
    User_Role    VARCHAR2(20)   DEFAULT 'Pharmacist' NOT NULL
                                CONSTRAINT chk_user_role CHECK (User_Role IN ('Admin', 'Pharmacist', 'Cashier')),
    Full_Name    VARCHAR2(100)  NOT NULL,
    Created_At   DATE           DEFAULT SYSDATE NOT NULL
);


-- 2. Supplier
-- Purpose: Pharmaceutical companies / distributors who supply medicines.
CREATE TABLE Supplier (
    Supplier_ID      VARCHAR2(20)   CONSTRAINT pk_supplier PRIMARY KEY,
    Supplier_Name    VARCHAR2(100)  NOT NULL,
    Contact_Number   VARCHAR2(15)   NOT NULL
                                    CONSTRAINT uq_supplier_contact UNIQUE,
    Email            VARCHAR2(100)  CONSTRAINT uq_supplier_email UNIQUE,
    Address          VARCHAR2(255),
    City             VARCHAR2(50),
    State            VARCHAR2(50)
);


-- 3. Customer
-- Purpose: Customers who purchase medicines; optionally linked to a doctor prescription.
CREATE TABLE Customer (
    Customer_ID          VARCHAR2(20)   CONSTRAINT pk_customer PRIMARY KEY,
    Customer_Name        VARCHAR2(100)  NOT NULL,
    Mobile_Number        VARCHAR2(15)   NOT NULL
                                        CONSTRAINT uq_customer_mobile UNIQUE,
    Email                VARCHAR2(100),
    Doctor_Name          VARCHAR2(100),
    Prescription_Number  VARCHAR2(50),
    Registration_Date    DATE           DEFAULT SYSDATE NOT NULL
);


-- 4. Medicine
-- Purpose: Core inventory table. Tracks every medicine in stock.
CREATE TABLE Medicine (
    Medicine_ID          VARCHAR2(20)    CONSTRAINT pk_medicine PRIMARY KEY,
    Medicine_Name        VARCHAR2(100)   NOT NULL,
    Category             VARCHAR2(50)    NOT NULL,
    Manufacturer         VARCHAR2(100)   NOT NULL,
    Batch_Number         VARCHAR2(50)    NOT NULL
                                         CONSTRAINT uq_medicine_batch UNIQUE,
    Manufacturing_Date   DATE,
    Expiry_Date          DATE            NOT NULL,
    Unit_Price           NUMBER(10, 2)   NOT NULL
                                         CONSTRAINT chk_unit_price CHECK (Unit_Price > 0),
    Available_Stock      NUMBER(10)      DEFAULT 0 NOT NULL
                                         CONSTRAINT chk_stock CHECK (Available_Stock >= 0),
    Reorder_Level        NUMBER(10)      DEFAULT 10 NOT NULL
                                         CONSTRAINT chk_reorder CHECK (Reorder_Level >= 0),
    Supplier_ID          VARCHAR2(20)    -- FK added in 02_foreign_keys.sql
);


-- 5. Sales
-- Purpose: Records each sale transaction (one row per medicine line sold).
CREATE TABLE Sales (
    Sale_ID        VARCHAR2(20)   CONSTRAINT pk_sales PRIMARY KEY,
    Customer_ID    VARCHAR2(20)   NOT NULL,     -- FK added later
    Medicine_ID    VARCHAR2(20)   NOT NULL,     -- FK added later
    Quantity_Sold  NUMBER(10)     NOT NULL
                                  CONSTRAINT chk_qty_sold CHECK (Quantity_Sold > 0),
    Sale_Date      DATE           DEFAULT SYSDATE NOT NULL
);


-- 6. Billing
-- Purpose: Financial record for each sale — GST, discount, payment info.
CREATE TABLE Billing (
    Bill_ID          VARCHAR2(20)   CONSTRAINT pk_billing PRIMARY KEY,
    Sale_ID          VARCHAR2(20)   NOT NULL
                                    CONSTRAINT uq_billing_sale UNIQUE,   -- FK added later
    Total_Amount     NUMBER(10, 2)  DEFAULT 0 NOT NULL
                                    CONSTRAINT chk_total_amt CHECK (Total_Amount >= 0),
    GST_Percent      NUMBER(5, 2)   DEFAULT 18.00
                                    CONSTRAINT chk_gst_pct CHECK (GST_Percent >= 0),
    GST_Amount       NUMBER(10, 2)  DEFAULT 0
                                    CONSTRAINT chk_gst_amt CHECK (GST_Amount >= 0),
    Discount_Percent NUMBER(5, 2)   DEFAULT 0
                                    CONSTRAINT chk_disc_pct CHECK (Discount_Percent >= 0 AND Discount_Percent <= 100),
    Discount_Amount  NUMBER(10, 2)  DEFAULT 0
                                    CONSTRAINT chk_disc_amt CHECK (Discount_Amount >= 0),
    Net_Amount       NUMBER(10, 2)  NOT NULL
                                    CONSTRAINT chk_net_amt CHECK (Net_Amount >= 0),
    Payment_Mode     VARCHAR2(30)   NOT NULL
                                    CONSTRAINT chk_pay_mode CHECK (Payment_Mode IN ('Cash', 'Card', 'UPI', 'Net Banking')),
    Payment_Status   VARCHAR2(20)   DEFAULT 'Unpaid' NOT NULL
                                    CONSTRAINT chk_pay_status CHECK (Payment_Status IN ('Paid', 'Unpaid')),
    Bill_Date        DATE           DEFAULT SYSDATE NOT NULL
);


COMMIT;
