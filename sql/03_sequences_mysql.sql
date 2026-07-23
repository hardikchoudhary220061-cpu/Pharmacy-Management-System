-- ==========================================================================
-- 03_sequences_mysql.sql
-- MySQL has no native CREATE SEQUENCE (unlike Oracle), so we simulate one
-- with a helper table + function. NOTE: your Python app currently generates
-- IDs itself (random SAL/BILL numbers) and does not call these, so this is
-- optional / for demonstration only.
-- Run Order: 3rd
-- ==========================================================================
USE pharmacy_db;

DROP TABLE IF EXISTS App_Sequences;
CREATE TABLE App_Sequences (
    Seq_Name  VARCHAR(30) PRIMARY KEY,
    Next_Val  INT NOT NULL
) ENGINE=InnoDB;

INSERT INTO App_Sequences (Seq_Name, Next_Val) VALUES
    ('seq_supplier_id', 100),
    ('seq_customer_id', 100),
    ('seq_medicine_id', 100),
    ('seq_sale_id', 100),
    ('seq_bill_id', 100);

DELIMITER $$
CREATE FUNCTION Seq_NextVal(p_seq_name VARCHAR(30))
RETURNS INT
DETERMINISTIC
MODIFIES SQL DATA
BEGIN
    DECLARE v_val INT;
    UPDATE App_Sequences SET Next_Val = Next_Val + 1 WHERE Seq_Name = p_seq_name;
    SELECT Next_Val INTO v_val FROM App_Sequences WHERE Seq_Name = p_seq_name;
    RETURN v_val;
END$$
DELIMITER ;

-- USAGE EXAMPLE:
-- SELECT CONCAT('SUP', LPAD(Seq_NextVal('seq_supplier_id'), 3, '0'));
