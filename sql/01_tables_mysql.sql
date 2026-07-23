-- ==========================================================================
-- 01_tables_mysql.sql
-- Pharmacy Management System - MySQL Port - Table Creation
-- Run Order: 1st
-- Run as: mysql -u pharmacy_admin -p pharmacy_db < 01_tables_mysql.sql
-- ==========================================================================

DROP DATABASE IF EXISTS pharmacy_db;
CREATE DATABASE pharmacy_db CHARACTER SET utf8mb4;
USE pharmacy_db;

-- Drop tables (child first) in case of re-run
DROP TABLE IF EXISTS Billing;
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS Medicine;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS User_Login;

-- 1. User_Login
CREATE TABLE User_Login (
    Username     VARCHAR(50)   PRIMARY KEY,
    Password     VARCHAR(255)  NOT NULL,
    User_Role    VARCHAR(20)   NOT NULL DEFAULT 'Pharmacist',
    Full_Name    VARCHAR(100)  NOT NULL,
    Created_At   DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_user_role CHECK (User_Role IN ('Admin', 'Pharmacist', 'Cashier'))
) ENGINE=InnoDB;

-- 2. Supplier
CREATE TABLE Supplier (
    Supplier_ID      VARCHAR(20)   PRIMARY KEY,
    Supplier_Name    VARCHAR(100)  NOT NULL,
    Contact_Number   VARCHAR(15)   NOT NULL UNIQUE,
    Email            VARCHAR(100)  UNIQUE,
    Address          VARCHAR(255),
    City             VARCHAR(50),
    State            VARCHAR(50)
) ENGINE=InnoDB;

-- 3. Customer
CREATE TABLE Customer (
    Customer_ID          VARCHAR(20)   PRIMARY KEY,
    Customer_Name        VARCHAR(100)  NOT NULL,
    Mobile_Number        VARCHAR(15)   NOT NULL UNIQUE,
    Email                VARCHAR(100),
    Doctor_Name          VARCHAR(100),
    Prescription_Number  VARCHAR(50),
    Registration_Date    DATE          NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- 4. Medicine
CREATE TABLE Medicine (
    Medicine_ID          VARCHAR(20)     PRIMARY KEY,
    Medicine_Name        VARCHAR(100)    NOT NULL,
    Category             VARCHAR(50)     NOT NULL,
    Manufacturer         VARCHAR(100)    NOT NULL,
    Batch_Number         VARCHAR(50)     NOT NULL UNIQUE,
    Manufacturing_Date   DATE,
    Expiry_Date          DATE            NOT NULL,
    Unit_Price           DECIMAL(10,2)   NOT NULL,
    Available_Stock      INT             NOT NULL DEFAULT 0,
    Reorder_Level        INT             NOT NULL DEFAULT 10,
    Supplier_ID          VARCHAR(20),
    CONSTRAINT chk_unit_price CHECK (Unit_Price > 0),
    CONSTRAINT chk_stock CHECK (Available_Stock >= 0),
    CONSTRAINT chk_reorder CHECK (Reorder_Level >= 0)
) ENGINE=InnoDB;

-- 5. Sales
CREATE TABLE Sales (
    Sale_ID        VARCHAR(20)   PRIMARY KEY,
    Customer_ID    VARCHAR(20)   NOT NULL,
    Medicine_ID    VARCHAR(20)   NOT NULL,
    Quantity_Sold  INT           NOT NULL,
    Sale_Date      DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_qty_sold CHECK (Quantity_Sold > 0)
) ENGINE=InnoDB;

-- 6. Billing
CREATE TABLE Billing (
    Bill_ID          VARCHAR(20)    PRIMARY KEY,
    Sale_ID          VARCHAR(20)    NOT NULL UNIQUE,
    Total_Amount     DECIMAL(10,2)  NOT NULL DEFAULT 0,
    GST_Percent      DECIMAL(5,2)   DEFAULT 18.00,
    GST_Amount       DECIMAL(10,2)  DEFAULT 0,
    Discount_Percent DECIMAL(5,2)   DEFAULT 0,
    Discount_Amount  DECIMAL(10,2)  DEFAULT 0,
    Net_Amount       DECIMAL(10,2)  NOT NULL,
    Payment_Mode     VARCHAR(30)    NOT NULL,
    Payment_Status   VARCHAR(20)    NOT NULL DEFAULT 'Unpaid',
    Bill_Date        DATE           NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_total_amt CHECK (Total_Amount >= 0),
    CONSTRAINT chk_gst_pct CHECK (GST_Percent >= 0),
    CONSTRAINT chk_gst_amt CHECK (GST_Amount >= 0),
    CONSTRAINT chk_disc_pct CHECK (Discount_Percent BETWEEN 0 AND 100),
    CONSTRAINT chk_disc_amt CHECK (Discount_Amount >= 0),
    CONSTRAINT chk_net_amt CHECK (Net_Amount >= 0),
    CONSTRAINT chk_pay_mode CHECK (Payment_Mode IN ('Cash', 'Card', 'UPI', 'Net Banking')),
    CONSTRAINT chk_pay_status CHECK (Payment_Status IN ('Paid', 'Unpaid'))
) ENGINE=InnoDB;
