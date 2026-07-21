import importlib
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


class TestPharmacyDatabase(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.db_module = importlib.import_module("utils.db_config")
        cls.db_module.initialize_database()

    def test_db_config_has_safe_connection_defaults(self):
        self.assertTrue(hasattr(self.db_module, "get_connection"))
        self.assertEqual(self.db_module.DB_USER, "pharmacy_admin")
        self.assertEqual(self.db_module.DB_PASSWORD, "your_password_here")
        self.assertEqual(self.db_module.DB_DSN, "localhost:1521/XEPDB1")

    def test_sqlite_schema_initializes(self):
        conn = self.db_module.get_connection()
        self.assertIsNotNone(conn)
        try:
            cursor = conn.cursor()
            cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='User_Login'")
            self.assertIsNotNone(cursor.fetchone())
            cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='Medicine'")
            self.assertIsNotNone(cursor.fetchone())
        finally:
            conn.close()

    def test_medicine_stock_and_query(self):
        results = self.db_module.execute_query("SELECT Medicine_ID, Available_Stock FROM Medicine")
        self.assertTrue(len(results) > 0)

    def test_expired_medicine_report_query(self):
        query = "SELECT Medicine_ID, Medicine_Name, Expiry_Date FROM Medicine WHERE Expiry_Date < date('now')"
        results = self.db_module.execute_query(query)
        self.assertIsInstance(results, list)

    def test_low_stock_report_query(self):
        query = "SELECT Medicine_ID, Medicine_Name, Available_Stock, Reorder_Level FROM Medicine WHERE Available_Stock <= Reorder_Level"
        results = self.db_module.execute_query(query)
        self.assertIsInstance(results, list)

    def test_sale_stock_deduction(self):
        # Insert temporary test medicine
        self.db_module.execute_non_query(
            "INSERT OR REPLACE INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number) VALUES (?, ?, ?)",
            ("SUPTEST", "Test Supplier", "9990001111")
        )
        self.db_module.execute_non_query(
            """INSERT OR REPLACE INTO Medicine 
               (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number, Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
            ("MEDTEST", "Test Tablet 500mg", "General", "TestCorp", "BTEST99", "2024-01-01", "2028-01-01", 10.0, 50, 5, "SUPTEST")
        )
        self.db_module.execute_non_query(
            "INSERT OR REPLACE INTO Customer (Customer_ID, Customer_Name, Mobile_Number) VALUES (?, ?, ?)",
            ("CUSTTEST", "Test Customer", "9991112222")
        )

        # Simulate Sale of 5 units
        res_sale = self.db_module.execute_non_query(
            "INSERT INTO Sales (Sale_ID, Customer_ID, Medicine_ID, Quantity_Sold) VALUES (?, ?, ?, ?)",
            ("SALTEST1", "CUSTTEST", "MEDTEST", 5)
        )
        self.assertTrue(res_sale)

        # Deduct stock
        self.db_module.execute_non_query(
            "UPDATE Medicine SET Available_Stock = Available_Stock - ? WHERE Medicine_ID = ?",
            (5, "MEDTEST")
        )

        # Verify new stock is 45
        stock_res = self.db_module.execute_query("SELECT Available_Stock FROM Medicine WHERE Medicine_ID = ?", ("MEDTEST",))
        self.assertEqual(stock_res[0][0], 45)


if __name__ == "__main__":
    unittest.main()
