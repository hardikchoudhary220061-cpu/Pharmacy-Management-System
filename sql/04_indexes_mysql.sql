-- ==========================================================================
-- 04_indexes_mysql.sql
-- Run Order: 4th
-- ==========================================================================
USE pharmacy_db;

CREATE INDEX idx_medicine_name     ON Medicine(Medicine_Name);
CREATE INDEX idx_medicine_category ON Medicine(Category);
CREATE INDEX idx_medicine_expiry   ON Medicine(Expiry_Date);
CREATE INDEX idx_medicine_stock    ON Medicine(Available_Stock);
CREATE INDEX idx_medicine_supplier ON Medicine(Supplier_ID);
CREATE INDEX idx_supplier_name     ON Supplier(Supplier_Name);
CREATE INDEX idx_customer_name     ON Customer(Customer_Name);
CREATE INDEX idx_sales_date        ON Sales(Sale_Date);
CREATE INDEX idx_sales_customer    ON Sales(Customer_ID);
CREATE INDEX idx_sales_medicine    ON Sales(Medicine_ID);
CREATE INDEX idx_billing_status    ON Billing(Payment_Status);
CREATE INDEX idx_billing_date      ON Billing(Bill_Date);
