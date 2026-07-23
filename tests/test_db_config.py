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

    def test_mysql_schema_initializes(self):
        conn = self.db_module.get_connection()
        self.assertIsNotNone(conn)
        try:
            cursor = conn.cursor()
            cursor.execute("SHOW TABLES LIKE 'User_Login'")
            self.assertIsNotNone(cursor.fetchone())
            cursor.execute("SHOW TABLES LIKE 'Medicine'")
            self.assertIsNotNone(cursor.fetchone())
        finally:
            conn.close()

    def test_medicine_stock_and_query(self):
        results = self.db_module.execute_query("SELECT Medicine_ID, Available_Stock FROM Medicine")
        self.assertTrue(len(results) > 0)

    def test_expired_medicine_report_query(self):
        query = "SELECT Medicine_ID, Medicine_Name, Expiry_Date FROM Medicine WHERE Expiry_Date < CURDATE()"
        results = self.db_module.execute_query(query)
        self.assertIsInstance(results, list)

    def test_low_stock_report_query(self):
        query = "SELECT Medicine_ID, Medicine_Name, Available_Stock, Reorder_Level FROM Medicine WHERE Available_Stock <= Reorder_Level"
        results = self.db_module.execute_query(query)
        self.assertIsInstance(results, list)


if __name__ == "__main__":
    unittest.main()

