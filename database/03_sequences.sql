-- ==========================================================================
-- 03_sequences.sql
-- Pharmacy Management System - Phase 2: Sequences for Auto-Generated IDs
-- Description: Creates sequences used to generate the numeric part of
--              each entity's primary key (e.g., SUP001, CUST002, MED015).
-- Run Order:   3rd (after 02_foreign_keys.sql)
-- ==========================================================================

-- ==========================================
-- SEQUENCES
-- ==========================================

-- Supplier ID sequence: generates 1, 2, 3, ... (prefix SUP in application)
CREATE SEQUENCE seq_supplier_id
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Customer ID sequence: generates 1, 2, 3, ... (prefix CUST in application)
CREATE SEQUENCE seq_customer_id
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Medicine ID sequence: generates 1, 2, 3, ... (prefix MED in application)
CREATE SEQUENCE seq_medicine_id
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Sale ID sequence: generates 1, 2, 3, ... (prefix SAL in application)
CREATE SEQUENCE seq_sale_id
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Bill ID sequence: generates 1, 2, 3, ... (prefix BILL in application)
CREATE SEQUENCE seq_bill_id
    START WITH 100
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;


-- ==========================================
-- USAGE EXAMPLE (for reference only, not executed):
-- ==========================================
-- INSERT INTO Supplier (Supplier_ID, ...)
-- VALUES ('SUP' || TO_CHAR(seq_supplier_id.NEXTVAL, 'FM000'), ...);
--
-- This produces: SUP100, SUP101, SUP102, ...
-- Seed data below uses hardcoded IDs (SUP001...) so sequences start at 100
-- to avoid collisions with sample data.
