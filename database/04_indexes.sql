-- ==========================================================================
-- 04_indexes.sql
-- Pharmacy Management System - Phase 2: Indexes
-- Description: Creates indexes on columns that are frequently used in
--              WHERE clauses, JOINs, ORDER BY, and report queries.
--              (Oracle automatically indexes PK and UNIQUE columns.)
-- Run Order:   4th (after 03_sequences.sql)
-- ==========================================================================

-- ==========================================
-- INDEXES
-- ==========================================

-- Medicine table: Name is the most common search field.
CREATE INDEX idx_medicine_name ON Medicine(Medicine_Name);

-- Medicine table: Category used for filtering in reports.
CREATE INDEX idx_medicine_category ON Medicine(Category);

-- Medicine table: Expiry Date used in expiry-alert and expired-medicine reports.
CREATE INDEX idx_medicine_expiry ON Medicine(Expiry_Date);

-- Medicine table: Available Stock used in low-stock alert queries.
CREATE INDEX idx_medicine_stock ON Medicine(Available_Stock);

-- Medicine table: Supplier_ID used in joins for supplier-purchase reports.
CREATE INDEX idx_medicine_supplier ON Medicine(Supplier_ID);

-- Supplier table: Name used for search.
CREATE INDEX idx_supplier_name ON Supplier(Supplier_Name);

-- Customer table: Name used for search.
CREATE INDEX idx_customer_name ON Customer(Customer_Name);

-- Sales table: Sale_Date used in daily/monthly sales reports.
CREATE INDEX idx_sales_date ON Sales(Sale_Date);

-- Sales table: Customer_ID used in joins.
CREATE INDEX idx_sales_customer ON Sales(Customer_ID);

-- Sales table: Medicine_ID used in joins.
CREATE INDEX idx_sales_medicine ON Sales(Medicine_ID);

-- Billing table: Payment_Status used for filtering paid/unpaid bills.
CREATE INDEX idx_billing_status ON Billing(Payment_Status);

-- Billing table: Bill_Date used for date-range reports.
CREATE INDEX idx_billing_date ON Billing(Bill_Date);
