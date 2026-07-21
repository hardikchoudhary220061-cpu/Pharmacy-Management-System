-- ==========================================================================
-- 02_foreign_keys.sql
-- Pharmacy Management System - Phase 2: ALTER TABLE for Foreign Keys
-- Description: Adds all Foreign Key constraints via ALTER TABLE.
--              Separated from CREATE TABLE for clean dependency management.
-- Run Order:   2nd (after 01_tables.sql)
-- ==========================================================================

-- ==========================================
-- FOREIGN KEY CONSTRAINTS
-- ==========================================

-- Medicine.Supplier_ID  -->  Supplier.Supplier_ID
ALTER TABLE Medicine
    ADD CONSTRAINT fk_medicine_supplier
    FOREIGN KEY (Supplier_ID) REFERENCES Supplier(Supplier_ID)
    ON DELETE SET NULL;

-- Sales.Customer_ID  -->  Customer.Customer_ID
ALTER TABLE Sales
    ADD CONSTRAINT fk_sales_customer
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
    ON DELETE CASCADE;

-- Sales.Medicine_ID  -->  Medicine.Medicine_ID
ALTER TABLE Sales
    ADD CONSTRAINT fk_sales_medicine
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
    ON DELETE CASCADE;

-- Billing.Sale_ID  -->  Sales.Sale_ID
ALTER TABLE Billing
    ADD CONSTRAINT fk_billing_sale
    FOREIGN KEY (Sale_ID) REFERENCES Sales(Sale_ID)
    ON DELETE CASCADE;

COMMIT;
