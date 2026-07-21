-- ==========================================================================
-- 06_insert_data.sql
-- Pharmacy Management System - Phase 2: Sample Data
-- Description: Inserts 15-20 realistic records into every table while
--              maintaining full referential integrity across all FKs.
--              Includes edge-case data for testing reports (expired, low stock).
-- Run Order:   6th (LAST - after all tables, FKs, sequences, indexes, views)
-- ==========================================================================


-- ==========================================
-- 1. User_Login  (5 records)
-- ==========================================
INSERT INTO User_Login (Username, Password, User_Role, Full_Name)
VALUES ('admin',        'admin123',    'Admin',       'System Administrator');

INSERT INTO User_Login (Username, Password, User_Role, Full_Name)
VALUES ('ravi_pharma',  'pharma@123',  'Pharmacist',  'Ravi Kulkarni');

INSERT INTO User_Login (Username, Password, User_Role, Full_Name)
VALUES ('priya_pharma', 'pharma@456',  'Pharmacist',  'Priya Joshi');

INSERT INTO User_Login (Username, Password, User_Role, Full_Name)
VALUES ('amit_cashier', 'cash@123',    'Cashier',     'Amit Verma');

INSERT INTO User_Login (Username, Password, User_Role, Full_Name)
VALUES ('neha_cashier', 'cash@456',    'Cashier',     'Neha Patil');


-- ==========================================
-- 2. Supplier  (15 records)
-- ==========================================
INSERT INTO Supplier VALUES ('SUP001', 'Cipla Ltd.',                '9876500001', 'sales@cipla.in',          'Plot 12, MIDC Kurkumbh',   'Pune',       'Maharashtra');
INSERT INTO Supplier VALUES ('SUP002', 'Sun Pharmaceutical',        '9876500002', 'orders@sunpharma.com',    'Survey No. 14, Halol',     'Panchmahal', 'Gujarat');
INSERT INTO Supplier VALUES ('SUP003', 'Dr. Reddys Laboratories',   '9876500003', 'supply@drreddys.com',     'Plot 8, Bachupally',       'Hyderabad',  'Telangana');
INSERT INTO Supplier VALUES ('SUP004', 'Lupin Limited',             '9876500004', 'pharma@lupin.com',        'Gat No. 1156, Ghotawade',  'Pune',       'Maharashtra');
INSERT INTO Supplier VALUES ('SUP005', 'Aurobindo Pharma',          '9876500005', 'info@aurobindo.com',      'Plot 2, Bachupally',       'Hyderabad',  'Telangana');
INSERT INTO Supplier VALUES ('SUP006', 'Torrent Pharmaceuticals',   '9876500006', 'contact@torrent.com',     'Off Ashram Road',          'Ahmedabad',  'Gujarat');
INSERT INTO Supplier VALUES ('SUP007', 'Zydus Lifesciences',        '9876500007', 'zydus@cadila.com',        'Zydus Tower, SG Highway',  'Ahmedabad',  'Gujarat');
INSERT INTO Supplier VALUES ('SUP008', 'Mankind Pharma',            '9876500008', 'info@mankind.in',         'Okhla Phase III',          'New Delhi',  'Delhi');
INSERT INTO Supplier VALUES ('SUP009', 'Alkem Laboratories',        '9876500009', 'supply@alkem.com',        'Devashish, Andheri',       'Mumbai',     'Maharashtra');
INSERT INTO Supplier VALUES ('SUP010', 'Glenmark Pharmaceuticals',  '9876500010', 'orders@glenmark.com',     'B/2 Mahalaxmi Chambers',   'Mumbai',     'Maharashtra');
INSERT INTO Supplier VALUES ('SUP011', 'Biocon Limited',            '9876500011', 'pharma@biocon.com',       '20th KM Hosur Road',       'Bangalore',  'Karnataka');
INSERT INTO Supplier VALUES ('SUP012', 'Natco Pharma',              '9876500012', 'info@natco.com',          'Banjara Hills, Road 2',    'Hyderabad',  'Telangana');
INSERT INTO Supplier VALUES ('SUP013', 'Ipca Laboratories',         '9876500013', 'sales@ipca.com',          '48, Kandivali Ind. Area',  'Mumbai',     'Maharashtra');
INSERT INTO Supplier VALUES ('SUP014', 'Abbott India',              '9876500014', 'india@abbott.com',        'Godrej BKC',               'Mumbai',     'Maharashtra');
INSERT INTO Supplier VALUES ('SUP015', 'Hetero Drugs',              '9876500015', 'orders@hetero.com',       'Sanath Nagar IE',          'Hyderabad',  'Telangana');


-- ==========================================
-- 3. Customer  (18 records)
-- ==========================================
INSERT INTO Customer VALUES ('CUST001', 'Rahul Sharma',     '9123400001', 'rahul.s@email.com',   'Dr. Anjali Mehta',  'RX2025001', TO_DATE('2025-01-10','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST002', 'Priya Desai',      '9123400002', 'priya.d@email.com',   'Dr. Ramesh Iyer',   'RX2025002', TO_DATE('2025-02-14','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST003', 'Amit Patel',       '9123400003', NULL,                  NULL,                NULL,        TO_DATE('2025-03-05','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST004', 'Sneha Kulkarni',   '9123400004', 'sneha.k@email.com',   'Dr. Varun Rao',     'RX2025004', TO_DATE('2025-03-20','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST005', 'Vikram Singh',     '9123400005', NULL,                  'Dr. Anjali Mehta',  'RX2025005', TO_DATE('2025-04-01','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST006', 'Meena Joshi',      '9123400006', 'meena.j@email.com',   'Dr. Sunil Patil',   'RX2025006', TO_DATE('2025-04-15','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST007', 'Rohan Gupta',      '9123400007', 'rohan.g@email.com',   NULL,                NULL,        TO_DATE('2025-05-02','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST008', 'Anita Reddy',      '9123400008', NULL,                  'Dr. Ramesh Iyer',   'RX2025008', TO_DATE('2025-05-18','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST009', 'Suresh Nair',      '9123400009', 'suresh.n@email.com',  'Dr. Kavita Deshpande','RX2025009',TO_DATE('2025-06-01','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST010', 'Kavita Bhosale',   '9123400010', NULL,                  'Dr. Varun Rao',     'RX2025010', TO_DATE('2025-06-12','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST011', 'Deepak Yadav',     '9123400011', 'deepak.y@email.com',  NULL,                NULL,        TO_DATE('2025-07-01','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST012', 'Pooja Tiwari',     '9123400012', 'pooja.t@email.com',   'Dr. Sunil Patil',   'RX2025012', TO_DATE('2025-07-10','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST013', 'Arjun Menon',      '9123400013', NULL,                  'Dr. Anjali Mehta',  'RX2025013', TO_DATE('2025-08-05','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST014', 'Nisha Chauhan',    '9123400014', 'nisha.c@email.com',   NULL,                NULL,        TO_DATE('2025-08-22','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST015', 'Manoj Pillai',     '9123400015', NULL,                  'Dr. Kavita Deshpande','RX2025015',TO_DATE('2025-09-10','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST016', 'Swati Gaikwad',    '9123400016', 'swati.g@email.com',   'Dr. Ramesh Iyer',   'RX2025016', TO_DATE('2025-09-28','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST017', 'Rajan Thakur',     '9123400017', NULL,                  NULL,                NULL,        TO_DATE('2025-10-15','YYYY-MM-DD'));
INSERT INTO Customer VALUES ('CUST018', 'Isha Pawar',       '9123400018', 'isha.p@email.com',    'Dr. Varun Rao',     'RX2025018', TO_DATE('2025-11-01','YYYY-MM-DD'));


-- ==========================================
-- 4. Medicine  (20 records)
-- ==========================================
-- Includes edge cases:
--   MED017, MED018 : expired medicines (expiry in 2024 / early 2025)
--   MED019, MED020 : low stock (stock <= reorder level)
--   MED015, MED016 : expiring within 30 days of Jul 2026 (for expiring-soon report)

INSERT INTO Medicine VALUES ('MED001', 'Paracetamol 500mg',      'Analgesic',        'Cipla',               'BATCH001', TO_DATE('2024-01-15','YYYY-MM-DD'), TO_DATE('2027-01-15','YYYY-MM-DD'), 25.00,  200, 20, 'SUP001');
INSERT INTO Medicine VALUES ('MED002', 'Amoxicillin 250mg',      'Antibiotic',        'Sun Pharmaceutical',  'BATCH002', TO_DATE('2024-03-01','YYYY-MM-DD'), TO_DATE('2027-03-01','YYYY-MM-DD'), 75.50,  150, 15, 'SUP002');
INSERT INTO Medicine VALUES ('MED003', 'Cetirizine 10mg',        'Antihistamine',     'Dr. Reddys',          'BATCH003', TO_DATE('2024-06-10','YYYY-MM-DD'), TO_DATE('2027-06-10','YYYY-MM-DD'), 15.00,  300, 25, 'SUP003');
INSERT INTO Medicine VALUES ('MED004', 'Metformin 500mg',        'Antidiabetic',      'Lupin',               'BATCH004', TO_DATE('2024-04-01','YYYY-MM-DD'), TO_DATE('2027-04-01','YYYY-MM-DD'), 45.00,  100, 10, 'SUP004');
INSERT INTO Medicine VALUES ('MED005', 'Atorvastatin 10mg',      'Cardiovascular',    'Aurobindo Pharma',    'BATCH005', TO_DATE('2024-05-20','YYYY-MM-DD'), TO_DATE('2027-05-20','YYYY-MM-DD'), 85.00,   80, 10, 'SUP005');
INSERT INTO Medicine VALUES ('MED006', 'Omeprazole 20mg',        'Gastrointestinal',  'Torrent Pharma',      'BATCH006', TO_DATE('2024-07-01','YYYY-MM-DD'), TO_DATE('2027-07-01','YYYY-MM-DD'), 55.00,  120, 15, 'SUP006');
INSERT INTO Medicine VALUES ('MED007', 'Amlodipine 5mg',         'Cardiovascular',    'Zydus Lifesciences',  'BATCH007', TO_DATE('2024-08-15','YYYY-MM-DD'), TO_DATE('2027-08-15','YYYY-MM-DD'), 30.00,  250, 20, 'SUP007');
INSERT INTO Medicine VALUES ('MED008', 'Azithromycin 500mg',     'Antibiotic',        'Mankind Pharma',      'BATCH008', TO_DATE('2024-09-01','YYYY-MM-DD'), TO_DATE('2027-09-01','YYYY-MM-DD'), 120.00, 90,  10, 'SUP008');
INSERT INTO Medicine VALUES ('MED009', 'Losartan 50mg',          'Cardiovascular',    'Alkem Labs',          'BATCH009', TO_DATE('2024-10-10','YYYY-MM-DD'), TO_DATE('2027-10-10','YYYY-MM-DD'), 65.00,  110, 15, 'SUP009');
INSERT INTO Medicine VALUES ('MED010', 'Pantoprazole 40mg',      'Gastrointestinal',  'Glenmark Pharma',     'BATCH010', TO_DATE('2024-11-01','YYYY-MM-DD'), TO_DATE('2027-11-01','YYYY-MM-DD'), 70.00,  140, 15, 'SUP010');
INSERT INTO Medicine VALUES ('MED011', 'Insulin Glargine 100IU', 'Antidiabetic',      'Biocon',              'BATCH011', TO_DATE('2025-01-05','YYYY-MM-DD'), TO_DATE('2027-01-05','YYYY-MM-DD'), 950.00,  40, 10, 'SUP011');
INSERT INTO Medicine VALUES ('MED012', 'Ibuprofen 400mg',        'Analgesic',         'Natco Pharma',        'BATCH012', TO_DATE('2025-02-10','YYYY-MM-DD'), TO_DATE('2027-08-10','YYYY-MM-DD'), 18.00,  350, 30, 'SUP012');
INSERT INTO Medicine VALUES ('MED013', 'Montelukast 10mg',       'Respiratory',       'Ipca Labs',           'BATCH013', TO_DATE('2025-03-01','YYYY-MM-DD'), TO_DATE('2027-09-01','YYYY-MM-DD'), 95.00,  75,  10, 'SUP013');
INSERT INTO Medicine VALUES ('MED014', 'Ciprofloxacin 500mg',    'Antibiotic',        'Abbott India',        'BATCH014', TO_DATE('2025-04-15','YYYY-MM-DD'), TO_DATE('2028-04-15','YYYY-MM-DD'), 62.00,  160, 20, 'SUP014');
INSERT INTO Medicine VALUES ('MED015', 'Dolo 650mg',             'Analgesic',         'Hetero Drugs',        'BATCH015', TO_DATE('2024-08-01','YYYY-MM-DD'), TO_DATE('2026-08-10','YYYY-MM-DD'), 32.00,  180, 20, 'SUP015');
INSERT INTO Medicine VALUES ('MED016', 'Ranitidine 150mg',       'Gastrointestinal',  'Cipla',               'BATCH016', TO_DATE('2024-09-01','YYYY-MM-DD'), TO_DATE('2026-08-15','YYYY-MM-DD'), 28.00,   60, 10, 'SUP001');
INSERT INTO Medicine VALUES ('MED017', 'Cough Syrup 100ml',      'Respiratory',       'Mankind Pharma',      'BATCH017', TO_DATE('2023-01-01','YYYY-MM-DD'), TO_DATE('2025-01-01','YYYY-MM-DD'), 85.00,   25, 10, 'SUP008');
INSERT INTO Medicine VALUES ('MED018', 'Vitamin D3 60K IU',      'Supplement',        'Abbott India',        'BATCH018', TO_DATE('2023-06-01','YYYY-MM-DD'), TO_DATE('2025-06-01','YYYY-MM-DD'), 120.00,  50, 10, 'SUP014');
INSERT INTO Medicine VALUES ('MED019', 'Aspirin 75mg',           'Analgesic',         'Cipla',               'BATCH019', TO_DATE('2025-01-01','YYYY-MM-DD'), TO_DATE('2028-01-01','YYYY-MM-DD'), 12.00,    3, 15, 'SUP001');
INSERT INTO Medicine VALUES ('MED020', 'Levothyroxine 50mcg',    'Thyroid',           'Sun Pharmaceutical',  'BATCH020', TO_DATE('2025-02-01','YYYY-MM-DD'), TO_DATE('2028-02-01','YYYY-MM-DD'), 55.00,    8, 10, 'SUP002');


-- ==========================================
-- 5. Sales  (20 records)
-- ==========================================
-- Sale_Date spread across recent dates for reporting variety.

INSERT INTO Sales VALUES ('SAL001', 'CUST001', 'MED001',  5,  TO_DATE('2026-07-21','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL002', 'CUST002', 'MED002',  3,  TO_DATE('2026-07-21','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL003', 'CUST003', 'MED003', 10,  TO_DATE('2026-07-21','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL004', 'CUST004', 'MED004',  2,  TO_DATE('2026-07-20','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL005', 'CUST005', 'MED005',  4,  TO_DATE('2026-07-20','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL006', 'CUST006', 'MED006',  6,  TO_DATE('2026-07-19','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL007', 'CUST007', 'MED007',  2,  TO_DATE('2026-07-19','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL008', 'CUST008', 'MED008',  1,  TO_DATE('2026-07-18','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL009', 'CUST009', 'MED009',  3,  TO_DATE('2026-07-18','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL010', 'CUST010', 'MED010',  5,  TO_DATE('2026-07-17','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL011', 'CUST011', 'MED011',  1,  TO_DATE('2026-07-17','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL012', 'CUST012', 'MED012',  8,  TO_DATE('2026-07-16','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL013', 'CUST013', 'MED013',  2,  TO_DATE('2026-07-16','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL014', 'CUST014', 'MED014',  4,  TO_DATE('2026-07-15','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL015', 'CUST015', 'MED001',  3,  TO_DATE('2026-07-15','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL016', 'CUST016', 'MED003',  6,  TO_DATE('2026-07-14','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL017', 'CUST001', 'MED007',  2,  TO_DATE('2026-07-14','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL018', 'CUST018', 'MED009',  5,  TO_DATE('2026-07-13','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL019', 'CUST005', 'MED012', 10,  TO_DATE('2026-07-13','YYYY-MM-DD'));
INSERT INTO Sales VALUES ('SAL020', 'CUST009', 'MED014',  3,  TO_DATE('2026-07-12','YYYY-MM-DD'));


-- ==========================================
-- 6. Billing  (20 records)
-- ==========================================
-- Each billing row corresponds to a Sale.
-- Formula: Total = Qty * Price
--          Discount_Amount = Total * Discount%/100
--          GST_Amount = (Total - Discount) * GST%/100
--          Net = (Total - Discount) + GST

-- SAL001: 5 * 25.00 = 125.00, 0% disc, 18% GST = 22.50, Net = 147.50
INSERT INTO Billing VALUES ('BILL001','SAL001', 125.00, 18.00, 22.50,  0.00,  0.00, 147.50, 'Cash',        'Paid',   TO_DATE('2026-07-21','YYYY-MM-DD'));
-- SAL002: 3 * 75.50 = 226.50, 5% disc = 11.33, GST on 215.17 = 38.73, Net = 253.90
INSERT INTO Billing VALUES ('BILL002','SAL002', 226.50, 18.00, 38.73,  5.00, 11.33, 253.90, 'UPI',         'Paid',   TO_DATE('2026-07-21','YYYY-MM-DD'));
-- SAL003: 10 * 15.00 = 150.00, 0% disc, GST = 27.00, Net = 177.00
INSERT INTO Billing VALUES ('BILL003','SAL003', 150.00, 18.00, 27.00,  0.00,  0.00, 177.00, 'Cash',        'Paid',   TO_DATE('2026-07-21','YYYY-MM-DD'));
-- SAL004: 2 * 45.00 = 90.00, 10% disc = 9.00, GST on 81.00 = 14.58, Net = 95.58
INSERT INTO Billing VALUES ('BILL004','SAL004',  90.00, 18.00, 14.58, 10.00,  9.00,  95.58, 'Card',        'Paid',   TO_DATE('2026-07-20','YYYY-MM-DD'));
-- SAL005: 4 * 85.00 = 340.00, 0% disc, GST = 61.20, Net = 401.20
INSERT INTO Billing VALUES ('BILL005','SAL005', 340.00, 18.00, 61.20,  0.00,  0.00, 401.20, 'UPI',         'Paid',   TO_DATE('2026-07-20','YYYY-MM-DD'));
-- SAL006: 6 * 55.00 = 330.00, 5% disc = 16.50, GST on 313.50 = 56.43, Net = 369.93
INSERT INTO Billing VALUES ('BILL006','SAL006', 330.00, 18.00, 56.43,  5.00, 16.50, 369.93, 'Net Banking', 'Paid',   TO_DATE('2026-07-19','YYYY-MM-DD'));
-- SAL007: 2 * 30.00 = 60.00, 0% disc, GST = 10.80, Net = 70.80
INSERT INTO Billing VALUES ('BILL007','SAL007',  60.00, 18.00, 10.80,  0.00,  0.00,  70.80, 'Cash',        'Paid',   TO_DATE('2026-07-19','YYYY-MM-DD'));
-- SAL008: 1 * 120.00 = 120.00, 0% disc, GST = 21.60, Net = 141.60
INSERT INTO Billing VALUES ('BILL008','SAL008', 120.00, 18.00, 21.60,  0.00,  0.00, 141.60, 'Card',        'Paid',   TO_DATE('2026-07-18','YYYY-MM-DD'));
-- SAL009: 3 * 65.00 = 195.00, 0% disc, GST = 35.10, Net = 230.10
INSERT INTO Billing VALUES ('BILL009','SAL009', 195.00, 18.00, 35.10,  0.00,  0.00, 230.10, 'UPI',         'Paid',   TO_DATE('2026-07-18','YYYY-MM-DD'));
-- SAL010: 5 * 70.00 = 350.00, 10% disc = 35.00, GST on 315.00 = 56.70, Net = 371.70
INSERT INTO Billing VALUES ('BILL010','SAL010', 350.00, 18.00, 56.70, 10.00, 35.00, 371.70, 'Cash',        'Paid',   TO_DATE('2026-07-17','YYYY-MM-DD'));
-- SAL011: 1 * 950.00 = 950.00, 0% disc, GST = 171.00, Net = 1121.00
INSERT INTO Billing VALUES ('BILL011','SAL011', 950.00, 18.00, 171.00, 0.00,  0.00, 1121.00,'Card',        'Paid',   TO_DATE('2026-07-17','YYYY-MM-DD'));
-- SAL012: 8 * 18.00 = 144.00, 0% disc, GST = 25.92, Net = 169.92
INSERT INTO Billing VALUES ('BILL012','SAL012', 144.00, 18.00, 25.92,  0.00,  0.00, 169.92, 'Cash',        'Paid',   TO_DATE('2026-07-16','YYYY-MM-DD'));
-- SAL013: 2 * 95.00 = 190.00, 5% disc = 9.50, GST on 180.50 = 32.49, Net = 212.99
INSERT INTO Billing VALUES ('BILL013','SAL013', 190.00, 18.00, 32.49,  5.00,  9.50, 212.99, 'UPI',         'Paid',   TO_DATE('2026-07-16','YYYY-MM-DD'));
-- SAL014: 4 * 62.00 = 248.00, 0% disc, GST = 44.64, Net = 292.64
INSERT INTO Billing VALUES ('BILL014','SAL014', 248.00, 18.00, 44.64,  0.00,  0.00, 292.64, 'Net Banking', 'Paid',   TO_DATE('2026-07-15','YYYY-MM-DD'));
-- SAL015: 3 * 25.00 = 75.00, 0% disc, GST = 13.50, Net = 88.50
INSERT INTO Billing VALUES ('BILL015','SAL015',  75.00, 18.00, 13.50,  0.00,  0.00,  88.50, 'Cash',        'Paid',   TO_DATE('2026-07-15','YYYY-MM-DD'));
-- SAL016: 6 * 15.00 = 90.00, 0% disc, GST = 16.20, Net = 106.20
INSERT INTO Billing VALUES ('BILL016','SAL016',  90.00, 18.00, 16.20,  0.00,  0.00, 106.20, 'UPI',         'Unpaid', TO_DATE('2026-07-14','YYYY-MM-DD'));
-- SAL017: 2 * 30.00 = 60.00, 0% disc, GST = 10.80, Net = 70.80
INSERT INTO Billing VALUES ('BILL017','SAL017',  60.00, 18.00, 10.80,  0.00,  0.00,  70.80, 'Cash',        'Paid',   TO_DATE('2026-07-14','YYYY-MM-DD'));
-- SAL018: 5 * 65.00 = 325.00, 5% disc = 16.25, GST on 308.75 = 55.58, Net = 364.33
INSERT INTO Billing VALUES ('BILL018','SAL018', 325.00, 18.00, 55.58,  5.00, 16.25, 364.33, 'Card',        'Unpaid', TO_DATE('2026-07-13','YYYY-MM-DD'));
-- SAL019: 10 * 18.00 = 180.00, 0% disc, GST = 32.40, Net = 212.40
INSERT INTO Billing VALUES ('BILL019','SAL019', 180.00, 18.00, 32.40,  0.00,  0.00, 212.40, 'Cash',        'Paid',   TO_DATE('2026-07-13','YYYY-MM-DD'));
-- SAL020: 3 * 62.00 = 186.00, 0% disc, GST = 33.48, Net = 219.48
INSERT INTO Billing VALUES ('BILL020','SAL020', 186.00, 18.00, 33.48,  0.00,  0.00, 219.48, 'UPI',         'Paid',   TO_DATE('2026-07-12','YYYY-MM-DD'));


COMMIT;


-- ==========================================
-- VERIFICATION QUERIES (run after all inserts)
-- ==========================================
-- SELECT 'User_Login'  AS Table_Name, COUNT(*) AS Records FROM User_Login  UNION ALL
-- SELECT 'Supplier',                  COUNT(*) FROM Supplier               UNION ALL
-- SELECT 'Customer',                  COUNT(*) FROM Customer               UNION ALL
-- SELECT 'Medicine',                  COUNT(*) FROM Medicine               UNION ALL
-- SELECT 'Sales',                     COUNT(*) FROM Sales                  UNION ALL
-- SELECT 'Billing',                   COUNT(*) FROM Billing;
--
-- Expected: User_Login=5, Supplier=15, Customer=18, Medicine=20, Sales=20, Billing=20
