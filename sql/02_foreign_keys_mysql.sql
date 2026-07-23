-- ==========================================================================
-- 02_foreign_keys_mysql.sql
-- Run Order: 2nd (after 01_tables_mysql.sql)
-- ==========================================================================
USE pharmacy_db;

ALTER TABLE Medicine
    ADD CONSTRAINT fk_medicine_supplier
    FOREIGN KEY (Supplier_ID) REFERENCES Supplier(Supplier_ID)
    ON DELETE SET NULL;

ALTER TABLE Sales
    ADD CONSTRAINT fk_sales_customer
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
    ON DELETE CASCADE;

ALTER TABLE Sales
    ADD CONSTRAINT fk_sales_medicine
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
    ON DELETE CASCADE;

ALTER TABLE Billing
    ADD CONSTRAINT fk_billing_sale
    FOREIGN KEY (Sale_ID) REFERENCES Sales(Sale_ID)
    ON DELETE CASCADE;
