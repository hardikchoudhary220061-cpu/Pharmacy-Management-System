-- ==========================================================================
-- 02_plsql.sql
-- Pharmacy Management System - Phase 3: PL/SQL Implementation
-- Description: Procedures, Functions, Triggers, Cursors, Exception Handling
-- Run Order:   7th (after all Phase 2 scripts)
-- ==========================================================================

SET SERVEROUTPUT ON;

-- ==========================================
-- PROCEDURES
-- ==========================================

-- 1. Register_Supplier
-- Inserts a new supplier record with full validation.
CREATE OR REPLACE PROCEDURE Register_Supplier (
    p_supplier_id    IN VARCHAR2,
    p_supplier_name  IN VARCHAR2,
    p_contact        IN VARCHAR2,
    p_email          IN VARCHAR2,
    p_address        IN VARCHAR2,
    p_city           IN VARCHAR2,
    p_state          IN VARCHAR2
) AS
BEGIN
    IF p_supplier_id IS NULL OR p_supplier_name IS NULL OR p_contact IS NULL THEN
        RAISE_APPLICATION_ERROR(-20010, 'Supplier ID, Name and Contact are mandatory.');
    END IF;

    INSERT INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number, Email, Address, City, State)
    VALUES (p_supplier_id, p_supplier_name, p_contact, p_email, p_address, p_city, p_state);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SUCCESS: Supplier ' || p_supplier_name || ' registered.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20011, 'Supplier with this ID, Contact or Email already exists.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20019, 'Register_Supplier failed: ' || SQLERRM);
END;
/


-- 2. Register_Customer
-- Inserts a new customer record with validation.
CREATE OR REPLACE PROCEDURE Register_Customer (
    p_customer_id    IN VARCHAR2,
    p_customer_name  IN VARCHAR2,
    p_mobile         IN VARCHAR2,
    p_email          IN VARCHAR2 DEFAULT NULL,
    p_doctor         IN VARCHAR2 DEFAULT NULL,
    p_prescription   IN VARCHAR2 DEFAULT NULL
) AS
BEGIN
    IF p_customer_id IS NULL OR p_customer_name IS NULL OR p_mobile IS NULL THEN
        RAISE_APPLICATION_ERROR(-20020, 'Customer ID, Name and Mobile are mandatory.');
    END IF;

    INSERT INTO Customer (Customer_ID, Customer_Name, Mobile_Number, Email, Doctor_Name, Prescription_Number)
    VALUES (p_customer_id, p_customer_name, p_mobile, p_email, p_doctor, p_prescription);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SUCCESS: Customer ' || p_customer_name || ' registered.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20021, 'Customer with this ID or Mobile already exists.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20029, 'Register_Customer failed: ' || SQLERRM);
END;
/


-- 3. Add_Medicine
-- Inserts a new medicine into inventory with supplier FK validation.
CREATE OR REPLACE PROCEDURE Add_Medicine (
    p_medicine_id    IN VARCHAR2,
    p_name           IN VARCHAR2,
    p_category       IN VARCHAR2,
    p_manufacturer   IN VARCHAR2,
    p_batch          IN VARCHAR2,
    p_mfg_date       IN DATE,
    p_exp_date       IN DATE,
    p_price          IN NUMBER,
    p_stock          IN NUMBER,
    p_reorder        IN NUMBER,
    p_supplier_id    IN VARCHAR2
) AS
    v_sup_count NUMBER;
    invalid_supplier EXCEPTION;
    PRAGMA EXCEPTION_INIT(invalid_supplier, -2291);
BEGIN
    IF p_medicine_id IS NULL OR p_name IS NULL OR p_batch IS NULL THEN
        RAISE_APPLICATION_ERROR(-20030, 'Medicine ID, Name and Batch Number are mandatory.');
    END IF;
    IF p_price <= 0 THEN
        RAISE_APPLICATION_ERROR(-20031, 'Unit Price must be greater than zero.');
    END IF;
    IF p_exp_date <= p_mfg_date THEN
        RAISE_APPLICATION_ERROR(-20032, 'Expiry Date must be after Manufacturing Date.');
    END IF;

    -- Validate Supplier exists
    IF p_supplier_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_sup_count FROM Supplier WHERE Supplier_ID = p_supplier_id;
        IF v_sup_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20033, 'Invalid Supplier ID: ' || p_supplier_id);
        END IF;
    END IF;

    INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number,
                          Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID)
    VALUES (p_medicine_id, p_name, p_category, p_manufacturer, p_batch,
            p_mfg_date, p_exp_date, p_price, p_stock, p_reorder, p_supplier_id);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SUCCESS: Medicine ' || p_name || ' added with stock ' || p_stock || '.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20034, 'Duplicate Medicine ID or Batch Number.');
    WHEN invalid_supplier THEN
        RAISE_APPLICATION_ERROR(-20033, 'Invalid Supplier ID.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20039, 'Add_Medicine failed: ' || SQLERRM);
END;
/


-- 4. Generate_Bill
-- Creates a billing record for an existing sale, computing GST, discount, and net.
CREATE OR REPLACE PROCEDURE Generate_Bill (
    p_bill_id        IN VARCHAR2,
    p_sale_id        IN VARCHAR2,
    p_discount_pct   IN NUMBER DEFAULT 0,
    p_gst_pct        IN NUMBER DEFAULT 18,
    p_payment_mode   IN VARCHAR2 DEFAULT 'Cash'
) AS
    v_qty            NUMBER;
    v_price          NUMBER;
    v_total          NUMBER;
    v_disc_amt       NUMBER;
    v_gst_amt        NUMBER;
    v_net            NUMBER;
BEGIN
    -- Fetch sale details
    BEGIN
        SELECT s.Quantity_Sold, m.Unit_Price
        INTO v_qty, v_price
        FROM Sales s
        JOIN Medicine m ON s.Medicine_ID = m.Medicine_ID
        WHERE s.Sale_ID = p_sale_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20040, 'Invalid Sale ID: ' || p_sale_id);
    END;

    -- Calculations
    v_total    := v_qty * v_price;
    v_disc_amt := ROUND(v_total * (p_discount_pct / 100), 2);
    v_gst_amt  := ROUND((v_total - v_disc_amt) * (p_gst_pct / 100), 2);
    v_net      := (v_total - v_disc_amt) + v_gst_amt;

    INSERT INTO Billing (Bill_ID, Sale_ID, Total_Amount, GST_Percent, GST_Amount,
                         Discount_Percent, Discount_Amount, Net_Amount, Payment_Mode, Payment_Status)
    VALUES (p_bill_id, p_sale_id, v_total, p_gst_pct, v_gst_amt,
            p_discount_pct, v_disc_amt, v_net, p_payment_mode, 'Paid');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('SUCCESS: Bill ' || p_bill_id || ' generated. Net = ' || v_net);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20041, 'Duplicate Bill ID or Sale already billed.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20049, 'Generate_Bill failed: ' || SQLERRM);
END;
/


-- ==========================================
-- FUNCTIONS
-- ==========================================

-- 1. Check_Medicine_Availability
-- Returns current available stock for a given Medicine_ID.  Returns -1 if not found.
CREATE OR REPLACE FUNCTION Check_Medicine_Availability (
    p_medicine_id IN VARCHAR2
) RETURN NUMBER IS
    v_stock NUMBER;
BEGIN
    SELECT Available_Stock INTO v_stock
    FROM Medicine
    WHERE Medicine_ID = p_medicine_id;
    RETURN v_stock;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;
END;
/


-- 2. Get_Medicine_Price
-- Returns unit price for a given Medicine_ID.  Returns -1 if not found.
CREATE OR REPLACE FUNCTION Get_Medicine_Price (
    p_medicine_id IN VARCHAR2
) RETURN NUMBER IS
    v_price NUMBER;
BEGIN
    SELECT Unit_Price INTO v_price
    FROM Medicine
    WHERE Medicine_ID = p_medicine_id;
    RETURN v_price;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;
END;
/


-- 3. Calculate_Discount_Amount
-- Pure calculation: returns discount amount from a gross total and percentage.
CREATE OR REPLACE FUNCTION Calculate_Discount_Amount (
    p_total_amount   IN NUMBER,
    p_discount_pct   IN NUMBER
) RETURN NUMBER IS
BEGIN
    IF p_discount_pct < 0 OR p_discount_pct > 100 THEN
        RETURN -1;
    END IF;
    RETURN ROUND(p_total_amount * (p_discount_pct / 100), 2);
END;
/


-- 4. Calculate_Total_Bill
-- Looks up an existing bill by Sale_ID and returns its Net_Amount.
CREATE OR REPLACE FUNCTION Calculate_Total_Bill (
    p_sale_id IN VARCHAR2
) RETURN NUMBER IS
    v_net NUMBER;
BEGIN
    SELECT Net_Amount INTO v_net
    FROM Billing
    WHERE Sale_ID = p_sale_id;
    RETURN v_net;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;
END;
/


-- ==========================================
-- TRIGGERS
-- ==========================================

-- Combined BEFORE INSERT trigger on Sales.
-- Enforces three business rules and performs one automatic action:
--   1. Prevents sale of expired medicines         (RAISE -20001)
--   2. Prevents sale when stock is insufficient    (RAISE -20002)
--   3. Automatically reduces Available_Stock
--   4. Logs a low-stock DBMS_OUTPUT alert if stock drops to/below reorder level
CREATE OR REPLACE TRIGGER trg_before_sale
BEFORE INSERT ON Sales
FOR EACH ROW
DECLARE
    v_stock      NUMBER;
    v_exp_date   DATE;
    v_reorder    NUMBER;
    v_med_name   VARCHAR2(100);
BEGIN
    -- Fetch medicine details
    BEGIN
        SELECT Available_Stock, Expiry_Date, Reorder_Level, Medicine_Name
        INTO v_stock, v_exp_date, v_reorder, v_med_name
        FROM Medicine
        WHERE Medicine_ID = :NEW.Medicine_ID;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Invalid Medicine ID: ' || :NEW.Medicine_ID);
    END;

    -- Rule 1: Block expired medicine sales
    IF v_exp_date < SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20001, 'Cannot sell expired medicine: ' || v_med_name
            || ' (expired ' || TO_CHAR(v_exp_date, 'YYYY-MM-DD') || ').');
    END IF;

    -- Rule 2: Block insufficient stock
    IF v_stock < :NEW.Quantity_Sold THEN
        RAISE_APPLICATION_ERROR(-20002, 'Insufficient stock for ' || v_med_name
            || '. Available: ' || v_stock || ', Requested: ' || :NEW.Quantity_Sold || '.');
    END IF;

    -- Action 3: Reduce stock
    UPDATE Medicine
    SET Available_Stock = Available_Stock - :NEW.Quantity_Sold
    WHERE Medicine_ID = :NEW.Medicine_ID;

    -- Action 4: Low-stock alert
    IF (v_stock - :NEW.Quantity_Sold) <= v_reorder THEN
        DBMS_OUTPUT.PUT_LINE('ALERT: Low stock for ' || v_med_name
            || ' (ID: ' || :NEW.Medicine_ID || '). Remaining: '
            || (v_stock - :NEW.Quantity_Sold) || '. Reorder level: ' || v_reorder || '.');
    END IF;
END;
/


-- ==========================================
-- CURSORS (Demonstration Script)
-- ==========================================
-- This anonymous block demonstrates an explicit cursor to list
-- medicines expiring within the next 30 days.
-- Run manually in SQL Developer to verify cursor behaviour.

/*
DECLARE
    CURSOR cur_expiring_medicines IS
        SELECT Medicine_ID, Medicine_Name, Batch_Number,
               TO_CHAR(Expiry_Date, 'YYYY-MM-DD') AS Exp_Date,
               Available_Stock
        FROM Medicine
        WHERE Expiry_Date BETWEEN SYSDATE AND (SYSDATE + 30)
        ORDER BY Expiry_Date;

    v_count NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('  Medicines Expiring in the Next 30 Days');
    DBMS_OUTPUT.PUT_LINE('========================================');

    FOR rec IN cur_expiring_medicines LOOP
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(v_count || '. ' || rec.Medicine_Name
            || ' | Batch: ' || rec.Batch_Number
            || ' | Expiry: ' || rec.Exp_Date
            || ' | Stock: ' || rec.Available_Stock);
    END LOOP;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No medicines expiring in the next 30 days.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('Total: ' || v_count || ' medicine(s).');
    END IF;
END;
/
*/


-- ==========================================
-- CURSOR 2: Low Stock Report (Demonstration)
-- ==========================================
/*
DECLARE
    CURSOR cur_low_stock IS
        SELECT m.Medicine_ID, m.Medicine_Name, m.Available_Stock,
               m.Reorder_Level, s.Supplier_Name, s.Contact_Number
        FROM Medicine m
        LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
        WHERE m.Available_Stock <= m.Reorder_Level
        ORDER BY m.Available_Stock;

    v_count NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('        Low Stock Alert Report           ');
    DBMS_OUTPUT.PUT_LINE('========================================');

    FOR rec IN cur_low_stock LOOP
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(v_count || '. ' || rec.Medicine_Name
            || ' | Stock: ' || rec.Available_Stock
            || '/' || rec.Reorder_Level
            || ' | Supplier: ' || NVL(rec.Supplier_Name, 'N/A')
            || ' | Contact: ' || NVL(rec.Contact_Number, 'N/A'));
    END LOOP;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('All medicines are adequately stocked.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('Total: ' || v_count || ' medicine(s) need reordering.');
    END IF;
END;
/
*/
