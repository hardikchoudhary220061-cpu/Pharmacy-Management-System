-- ==========================================================================
-- 05_views.sql
-- Pharmacy Management System - Phase 2: Views for Reporting
-- Description: Creates reusable views for the Reports module.
-- Run Order:   5th (after 04_indexes.sql)
-- ==========================================================================

-- ==========================================
-- VIEWS
-- ==========================================

-- 1. VW_MEDICINE_STOCK
-- Purpose: Medicine Availability Report — shows current stock with supplier info.
CREATE OR REPLACE VIEW vw_medicine_stock AS
SELECT
    m.Medicine_ID,
    m.Medicine_Name,
    m.Category,
    m.Manufacturer,
    m.Batch_Number,
    m.Unit_Price,
    m.Available_Stock,
    m.Reorder_Level,
    TO_CHAR(m.Expiry_Date, 'YYYY-MM-DD')  AS Expiry_Date,
    s.Supplier_Name,
    s.Contact_Number                        AS Supplier_Contact
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
ORDER BY m.Medicine_Name;


-- 2. VW_EXPIRED_MEDICINES
-- Purpose: Lists all medicines whose Expiry_Date is before today.
CREATE OR REPLACE VIEW vw_expired_medicines AS
SELECT
    m.Medicine_ID,
    m.Medicine_Name,
    m.Batch_Number,
    m.Manufacturer,
    TO_CHAR(m.Expiry_Date, 'YYYY-MM-DD')  AS Expiry_Date,
    m.Available_Stock,
    s.Supplier_Name
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Expiry_Date < SYSDATE
ORDER BY m.Expiry_Date;


-- 3. VW_LOW_STOCK_ALERT
-- Purpose: Lists medicines whose stock is at or below the reorder level.
CREATE OR REPLACE VIEW vw_low_stock_alert AS
SELECT
    m.Medicine_ID,
    m.Medicine_Name,
    m.Category,
    m.Available_Stock,
    m.Reorder_Level,
    (m.Reorder_Level - m.Available_Stock)  AS Units_Short,
    s.Supplier_Name,
    s.Contact_Number                        AS Supplier_Contact
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Available_Stock <= m.Reorder_Level
ORDER BY m.Available_Stock;


-- 4. VW_EXPIRING_SOON
-- Purpose: Medicines expiring within the next 30 days (not yet expired).
CREATE OR REPLACE VIEW vw_expiring_soon AS
SELECT
    m.Medicine_ID,
    m.Medicine_Name,
    m.Batch_Number,
    TO_CHAR(m.Expiry_Date, 'YYYY-MM-DD')  AS Expiry_Date,
    TRUNC(m.Expiry_Date - SYSDATE)         AS Days_Remaining,
    m.Available_Stock,
    s.Supplier_Name
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Expiry_Date BETWEEN SYSDATE AND (SYSDATE + 30)
ORDER BY m.Expiry_Date;


-- 5. VW_DAILY_SALES_REPORT
-- Purpose: All sales made today, joined with customer and medicine details.
CREATE OR REPLACE VIEW vw_daily_sales_report AS
SELECT
    sa.Sale_ID,
    c.Customer_Name,
    c.Mobile_Number,
    m.Medicine_Name,
    sa.Quantity_Sold,
    m.Unit_Price,
    (sa.Quantity_Sold * m.Unit_Price)       AS Gross_Amount,
    TO_CHAR(sa.Sale_Date, 'YYYY-MM-DD')    AS Sale_Date,
    b.Net_Amount,
    b.Payment_Mode,
    b.Payment_Status
FROM Sales sa
JOIN Customer c  ON sa.Customer_ID = c.Customer_ID
JOIN Medicine m  ON sa.Medicine_ID = m.Medicine_ID
LEFT JOIN Billing b ON sa.Sale_ID = b.Sale_ID
WHERE TRUNC(sa.Sale_Date) = TRUNC(SYSDATE)
ORDER BY sa.Sale_ID;


-- 6. VW_SALES_BILLING_DETAILS
-- Purpose: Complete sales + billing details for any date range (all records).
CREATE OR REPLACE VIEW vw_sales_billing_details AS
SELECT
    b.Bill_ID,
    sa.Sale_ID,
    TO_CHAR(sa.Sale_Date, 'YYYY-MM-DD')    AS Sale_Date,
    c.Customer_ID,
    c.Customer_Name,
    m.Medicine_ID,
    m.Medicine_Name,
    sa.Quantity_Sold,
    m.Unit_Price,
    b.Total_Amount,
    b.GST_Percent,
    b.GST_Amount,
    b.Discount_Percent,
    b.Discount_Amount,
    b.Net_Amount,
    b.Payment_Mode,
    b.Payment_Status
FROM Billing b
JOIN Sales sa    ON b.Sale_ID   = sa.Sale_ID
JOIN Customer c  ON sa.Customer_ID = c.Customer_ID
JOIN Medicine m  ON sa.Medicine_ID = m.Medicine_ID
ORDER BY b.Bill_ID;


-- 7. VW_SUPPLIER_MEDICINES
-- Purpose: Supplier-wise medicine listing for purchase tracking / reorder decisions.
CREATE OR REPLACE VIEW vw_supplier_medicines AS
SELECT
    s.Supplier_ID,
    s.Supplier_Name,
    s.Contact_Number,
    s.City,
    m.Medicine_ID,
    m.Medicine_Name,
    m.Category,
    m.Available_Stock,
    m.Unit_Price,
    TO_CHAR(m.Expiry_Date, 'YYYY-MM-DD')  AS Expiry_Date
FROM Supplier s
JOIN Medicine m ON s.Supplier_ID = m.Supplier_ID
ORDER BY s.Supplier_Name, m.Medicine_Name;
