-- ==========================================================================
-- 02_plsql_mysql.sql
-- Pharmacy Management System - MySQL Port of Procedures/Functions/Triggers
-- Run Order: 7th (after all other MySQL scripts)
-- Run as: mysql -u pharmacy_admin -p pharmacy_db < 02_plsql_mysql.sql
-- ==========================================================================
USE pharmacy_db;

DROP PROCEDURE IF EXISTS Register_Supplier;
DROP PROCEDURE IF EXISTS Register_Customer;
DROP PROCEDURE IF EXISTS Add_Medicine;
DROP PROCEDURE IF EXISTS Generate_Bill;
DROP FUNCTION IF EXISTS Check_Medicine_Availability;
DROP FUNCTION IF EXISTS Get_Medicine_Price;
DROP FUNCTION IF EXISTS Calculate_Discount_Amount;
DROP FUNCTION IF EXISTS Calculate_Total_Bill;
DROP TRIGGER IF EXISTS trg_before_sale;
DROP PROCEDURE IF EXISTS List_Expiring_Medicines;
DROP PROCEDURE IF EXISTS List_Low_Stock;

-- ==========================================
-- PROCEDURES
-- ==========================================

DELIMITER $$

-- 1. Register_Supplier
CREATE PROCEDURE Register_Supplier (
    IN p_supplier_id   VARCHAR(20),
    IN p_supplier_name VARCHAR(100),
    IN p_contact       VARCHAR(15),
    IN p_email         VARCHAR(100),
    IN p_address       VARCHAR(255),
    IN p_city          VARCHAR(50),
    IN p_state         VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1062  -- duplicate key
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier with this ID, Contact or Email already exists.';

    IF p_supplier_id IS NULL OR p_supplier_name IS NULL OR p_contact IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier ID, Name and Contact are mandatory.';
    END IF;

    INSERT INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number, Email, Address, City, State)
    VALUES (p_supplier_id, p_supplier_name, p_contact, p_email, p_address, p_city, p_state);
END$$

-- 2. Register_Customer
CREATE PROCEDURE Register_Customer (
    IN p_customer_id   VARCHAR(20),
    IN p_customer_name VARCHAR(100),
    IN p_mobile        VARCHAR(15),
    IN p_email         VARCHAR(100),
    IN p_doctor        VARCHAR(100),
    IN p_prescription  VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1062
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer with this ID or Mobile already exists.';

    IF p_customer_id IS NULL OR p_customer_name IS NULL OR p_mobile IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer ID, Name and Mobile are mandatory.';
    END IF;

    INSERT INTO Customer (Customer_ID, Customer_Name, Mobile_Number, Email, Doctor_Name, Prescription_Number)
    VALUES (p_customer_id, p_customer_name, p_mobile, p_email, p_doctor, p_prescription);
END$$

-- 3. Add_Medicine
CREATE PROCEDURE Add_Medicine (
    IN p_medicine_id  VARCHAR(20),
    IN p_name         VARCHAR(100),
    IN p_category     VARCHAR(50),
    IN p_manufacturer VARCHAR(100),
    IN p_batch        VARCHAR(50),
    IN p_mfg_date     DATE,
    IN p_exp_date     DATE,
    IN p_price        DECIMAL(10,2),
    IN p_stock        INT,
    IN p_reorder      INT,
    IN p_supplier_id  VARCHAR(20)
)
BEGIN
    DECLARE v_sup_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR 1062
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Duplicate Medicine ID or Batch Number.';

    IF p_medicine_id IS NULL OR p_name IS NULL OR p_batch IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Medicine ID, Name and Batch Number are mandatory.';
    END IF;
    IF p_price <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unit Price must be greater than zero.';
    END IF;
    IF p_exp_date <= p_mfg_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expiry Date must be after Manufacturing Date.';
    END IF;

    IF p_supplier_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_sup_count FROM Supplier WHERE Supplier_ID = p_supplier_id;
        IF v_sup_count = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Supplier ID.';
        END IF;
    END IF;

    INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number,
                          Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID)
    VALUES (p_medicine_id, p_name, p_category, p_manufacturer, p_batch,
            p_mfg_date, p_exp_date, p_price, p_stock, p_reorder, p_supplier_id);
END$$

-- 4. Generate_Bill
CREATE PROCEDURE Generate_Bill (
    IN p_bill_id      VARCHAR(20),
    IN p_sale_id      VARCHAR(20),
    IN p_discount_pct DECIMAL(5,2),
    IN p_gst_pct      DECIMAL(5,2),
    IN p_payment_mode VARCHAR(30)
)
BEGIN
    DECLARE v_qty      INT;
    DECLARE v_price    DECIMAL(10,2);
    DECLARE v_total    DECIMAL(10,2);
    DECLARE v_disc_amt DECIMAL(10,2);
    DECLARE v_gst_amt  DECIMAL(10,2);
    DECLARE v_net      DECIMAL(10,2);
    DECLARE v_found    INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR 1062
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Duplicate Bill ID or Sale already billed.';

    SELECT COUNT(*) INTO v_found FROM Sales WHERE Sale_ID = p_sale_id;
    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Sale ID.';
    END IF;

    SELECT s.Quantity_Sold, m.Unit_Price INTO v_qty, v_price
    FROM Sales s JOIN Medicine m ON s.Medicine_ID = m.Medicine_ID
    WHERE s.Sale_ID = p_sale_id;

    SET v_total    = v_qty * v_price;
    SET v_disc_amt = ROUND(v_total * (p_discount_pct / 100), 2);
    SET v_gst_amt  = ROUND((v_total - v_disc_amt) * (p_gst_pct / 100), 2);
    SET v_net      = (v_total - v_disc_amt) + v_gst_amt;

    INSERT INTO Billing (Bill_ID, Sale_ID, Total_Amount, GST_Percent, GST_Amount,
                         Discount_Percent, Discount_Amount, Net_Amount, Payment_Mode, Payment_Status)
    VALUES (p_bill_id, p_sale_id, v_total, p_gst_pct, v_gst_amt,
            p_discount_pct, v_disc_amt, v_net, p_payment_mode, 'Paid');
END$$

-- ==========================================
-- FUNCTIONS
-- ==========================================

-- 1. Check_Medicine_Availability
CREATE FUNCTION Check_Medicine_Availability (p_medicine_id VARCHAR(20))
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_stock INT DEFAULT -1;
    SELECT Available_Stock INTO v_stock FROM Medicine WHERE Medicine_ID = p_medicine_id;
    RETURN IFNULL(v_stock, -1);
END$$

-- 2. Get_Medicine_Price
CREATE FUNCTION Get_Medicine_Price (p_medicine_id VARCHAR(20))
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_price DECIMAL(10,2) DEFAULT -1;
    SELECT Unit_Price INTO v_price FROM Medicine WHERE Medicine_ID = p_medicine_id;
    RETURN IFNULL(v_price, -1);
END$$

-- 3. Calculate_Discount_Amount
CREATE FUNCTION Calculate_Discount_Amount (p_total_amount DECIMAL(10,2), p_discount_pct DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_discount_pct < 0 OR p_discount_pct > 100 THEN
        RETURN -1;
    END IF;
    RETURN ROUND(p_total_amount * (p_discount_pct / 100), 2);
END$$

-- 4. Calculate_Total_Bill
CREATE FUNCTION Calculate_Total_Bill (p_sale_id VARCHAR(20))
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_net DECIMAL(10,2) DEFAULT -1;
    SELECT Net_Amount INTO v_net FROM Billing WHERE Sale_ID = p_sale_id;
    RETURN IFNULL(v_net, -1);
END$$

-- ==========================================
-- TRIGGER
-- ==========================================
-- BEFORE INSERT on Sales: blocks expired-medicine sales, blocks
-- insufficient-stock sales, and auto-deducts stock.
-- NOTE: because this trigger deducts stock automatically, the Python app
-- must NOT also run a manual "UPDATE Medicine SET Available_Stock..." after
-- inserting a Sale row, or stock will be deducted twice.
CREATE TRIGGER trg_before_sale
BEFORE INSERT ON Sales
FOR EACH ROW
BEGIN
    DECLARE v_stock    INT;
    DECLARE v_exp_date DATE;
    DECLARE v_reorder  INT;
    DECLARE v_med_name VARCHAR(100);
    DECLARE v_found    INT DEFAULT 0;

    SELECT COUNT(*) INTO v_found FROM Medicine WHERE Medicine_ID = NEW.Medicine_ID;
    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Medicine ID.';
    END IF;

    SELECT Available_Stock, Expiry_Date, Reorder_Level, Medicine_Name
    INTO v_stock, v_exp_date, v_reorder, v_med_name
    FROM Medicine WHERE Medicine_ID = NEW.Medicine_ID;

    IF v_exp_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot sell expired medicine.';
    END IF;

    IF v_stock < NEW.Quantity_Sold THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for this medicine.';
    END IF;

    UPDATE Medicine
    SET Available_Stock = Available_Stock - NEW.Quantity_Sold
    WHERE Medicine_ID = NEW.Medicine_ID;
END$$

-- ==========================================
-- "CURSOR" REPORTS
-- MySQL cursors only exist inside stored routines (no anonymous PL/SQL
-- blocks like Oracle). These procedures use explicit cursors internally
-- and return a result set - call them with: CALL List_Expiring_Medicines();
-- ==========================================

CREATE PROCEDURE List_Expiring_Medicines()
BEGIN
    SELECT Medicine_ID, Medicine_Name, Batch_Number,
           DATE_FORMAT(Expiry_Date, '%Y-%m-%d') AS Exp_Date,
           Available_Stock
    FROM Medicine
    WHERE Expiry_Date BETWEEN CURDATE() AND (CURDATE() + INTERVAL 30 DAY)
    ORDER BY Expiry_Date;
END$$

CREATE PROCEDURE List_Low_Stock()
BEGIN
    SELECT m.Medicine_ID, m.Medicine_Name, m.Available_Stock, m.Reorder_Level,
           IFNULL(s.Supplier_Name, 'N/A') AS Supplier_Name,
           IFNULL(s.Contact_Number, 'N/A') AS Supplier_Contact
    FROM Medicine m
    LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
    WHERE m.Available_Stock <= m.Reorder_Level
    ORDER BY m.Available_Stock;
END$$

DELIMITER ;
