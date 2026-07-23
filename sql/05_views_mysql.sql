-- ==========================================================================
-- 05_views_mysql.sql
-- Run Order: 5th
-- ==========================================================================
USE pharmacy_db;

CREATE OR REPLACE VIEW vw_medicine_stock AS
SELECT
    m.Medicine_ID, m.Medicine_Name, m.Category, m.Manufacturer, m.Batch_Number,
    m.Unit_Price, m.Available_Stock, m.Reorder_Level,
    DATE_FORMAT(m.Expiry_Date, '%Y-%m-%d') AS Expiry_Date,
    s.Supplier_Name, s.Contact_Number AS Supplier_Contact
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
ORDER BY m.Medicine_Name;

CREATE OR REPLACE VIEW vw_expired_medicines AS
SELECT
    m.Medicine_ID, m.Medicine_Name, m.Batch_Number, m.Manufacturer,
    DATE_FORMAT(m.Expiry_Date, '%Y-%m-%d') AS Expiry_Date,
    m.Available_Stock, s.Supplier_Name
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Expiry_Date < CURDATE()
ORDER BY m.Expiry_Date;

CREATE OR REPLACE VIEW vw_low_stock_alert AS
SELECT
    m.Medicine_ID, m.Medicine_Name, m.Category, m.Available_Stock, m.Reorder_Level,
    (m.Reorder_Level - m.Available_Stock) AS Units_Short,
    s.Supplier_Name, s.Contact_Number AS Supplier_Contact
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Available_Stock <= m.Reorder_Level
ORDER BY m.Available_Stock;

CREATE OR REPLACE VIEW vw_expiring_soon AS
SELECT
    m.Medicine_ID, m.Medicine_Name, m.Batch_Number,
    DATE_FORMAT(m.Expiry_Date, '%Y-%m-%d') AS Expiry_Date,
    DATEDIFF(m.Expiry_Date, CURDATE()) AS Days_Remaining,
    m.Available_Stock, s.Supplier_Name
FROM Medicine m
LEFT JOIN Supplier s ON m.Supplier_ID = s.Supplier_ID
WHERE m.Expiry_Date BETWEEN CURDATE() AND (CURDATE() + INTERVAL 30 DAY)
ORDER BY m.Expiry_Date;

CREATE OR REPLACE VIEW vw_daily_sales_report AS
SELECT
    sa.Sale_ID, c.Customer_Name, c.Mobile_Number, m.Medicine_Name,
    sa.Quantity_Sold, m.Unit_Price,
    (sa.Quantity_Sold * m.Unit_Price) AS Gross_Amount,
    DATE_FORMAT(sa.Sale_Date, '%Y-%m-%d') AS Sale_Date,
    b.Net_Amount, b.Payment_Mode, b.Payment_Status
FROM Sales sa
JOIN Customer c ON sa.Customer_ID = c.Customer_ID
JOIN Medicine m ON sa.Medicine_ID = m.Medicine_ID
LEFT JOIN Billing b ON sa.Sale_ID = b.Sale_ID
WHERE sa.Sale_Date = CURDATE()
ORDER BY sa.Sale_ID;

CREATE OR REPLACE VIEW vw_sales_billing_details AS
SELECT
    b.Bill_ID, sa.Sale_ID,
    DATE_FORMAT(sa.Sale_Date, '%Y-%m-%d') AS Sale_Date,
    c.Customer_ID, c.Customer_Name, m.Medicine_ID, m.Medicine_Name,
    sa.Quantity_Sold, m.Unit_Price,
    b.Total_Amount, b.GST_Percent, b.GST_Amount,
    b.Discount_Percent, b.Discount_Amount, b.Net_Amount,
    b.Payment_Mode, b.Payment_Status
FROM Billing b
JOIN Sales sa   ON b.Sale_ID = sa.Sale_ID
JOIN Customer c ON sa.Customer_ID = c.Customer_ID
JOIN Medicine m ON sa.Medicine_ID = m.Medicine_ID
ORDER BY b.Bill_ID;

CREATE OR REPLACE VIEW vw_supplier_medicines AS
SELECT
    s.Supplier_ID, s.Supplier_Name, s.Contact_Number, s.City,
    m.Medicine_ID, m.Medicine_Name, m.Category, m.Available_Stock, m.Unit_Price,
    DATE_FORMAT(m.Expiry_Date, '%Y-%m-%d') AS Expiry_Date
FROM Supplier s
JOIN Medicine m ON s.Supplier_ID = m.Supplier_ID
ORDER BY s.Supplier_Name, m.Medicine_Name;
