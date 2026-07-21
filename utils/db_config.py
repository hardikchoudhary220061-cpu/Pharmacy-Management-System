# utils/db_config.py
import sqlite3
from pathlib import Path

DB_USER = "pharmacy_admin"
DB_PASSWORD = "your_password_here"
DB_DSN = "localhost:1521/XEPDB1"

BASE_DIR = Path(__file__).resolve().parents[1]
DB_PATH = BASE_DIR / "database" / "pharmacy.db"


def _get_sqlite_connection():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def initialize_database():
    conn = _get_sqlite_connection()
    try:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS User_Login (
                Username TEXT PRIMARY KEY,
                Password TEXT NOT NULL,
                User_Role TEXT NOT NULL DEFAULT 'Pharmacist',
                Full_Name TEXT NOT NULL,
                Created_At TEXT NOT NULL DEFAULT CURRENT_DATE
            );

            CREATE TABLE IF NOT EXISTS Supplier (
                Supplier_ID TEXT PRIMARY KEY,
                Supplier_Name TEXT NOT NULL,
                Contact_Number TEXT NOT NULL UNIQUE,
                Email TEXT UNIQUE,
                Address TEXT,
                City TEXT,
                State TEXT
            );

            CREATE TABLE IF NOT EXISTS Customer (
                Customer_ID TEXT PRIMARY KEY,
                Customer_Name TEXT NOT NULL,
                Mobile_Number TEXT NOT NULL UNIQUE,
                Email TEXT,
                Doctor_Name TEXT,
                Prescription_Number TEXT,
                Registration_Date TEXT NOT NULL DEFAULT CURRENT_DATE
            );

            CREATE TABLE IF NOT EXISTS Medicine (
                Medicine_ID TEXT PRIMARY KEY,
                Medicine_Name TEXT NOT NULL,
                Category TEXT NOT NULL,
                Manufacturer TEXT NOT NULL,
                Batch_Number TEXT NOT NULL UNIQUE,
                Manufacturing_Date TEXT,
                Expiry_Date TEXT NOT NULL,
                Unit_Price REAL NOT NULL,
                Available_Stock INTEGER NOT NULL DEFAULT 0,
                Reorder_Level INTEGER NOT NULL DEFAULT 10,
                Supplier_ID TEXT
            );

            CREATE TABLE IF NOT EXISTS Sales (
                Sale_ID TEXT PRIMARY KEY,
                Customer_ID TEXT NOT NULL,
                Medicine_ID TEXT NOT NULL,
                Quantity_Sold INTEGER NOT NULL,
                Sale_Date TEXT NOT NULL DEFAULT CURRENT_DATE
            );

            CREATE TABLE IF NOT EXISTS Billing (
                Bill_ID TEXT PRIMARY KEY,
                Sale_ID TEXT NOT NULL UNIQUE,
                Total_Amount REAL NOT NULL DEFAULT 0,
                GST_Percent REAL NOT NULL DEFAULT 18.0,
                GST_Amount REAL NOT NULL DEFAULT 0,
                Discount_Percent REAL NOT NULL DEFAULT 0,
                Discount_Amount REAL NOT NULL DEFAULT 0,
                Net_Amount REAL NOT NULL,
                Payment_Mode TEXT NOT NULL,
                Payment_Status TEXT NOT NULL DEFAULT 'Unpaid',
                Bill_Date TEXT NOT NULL DEFAULT CURRENT_DATE
            );
            """
        )

        conn.execute(
            "INSERT OR IGNORE INTO User_Login (Username, Password, User_Role, Full_Name) VALUES (?, ?, ?, ?)",
            ("admin", "admin", "Admin", "System Administrator"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO User_Login (Username, Password, User_Role, Full_Name) VALUES (?, ?, ?, ?)",
            ("cashier", "cashier", "Cashier", "Pharmacy Cashier"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number, Email, Address, City, State) VALUES (?, ?, ?, ?, ?, ?, ?)",
            ("SUP001", "Cipla Ltd.", "9876500001", "sales@cipla.in", "Plot 12, MIDC Kurkumbh", "Pune", "Maharashtra"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number, Email, Address, City, State) VALUES (?, ?, ?, ?, ?, ?, ?)",
            ("SUP002", "Sun Pharmaceutical", "9876500002", "orders@sunpharma.com", "Survey No. 14, Halol", "Panchmahal", "Gujarat"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Customer (Customer_ID, Customer_Name, Mobile_Number, Email, Doctor_Name, Prescription_Number) VALUES (?, ?, ?, ?, ?, ?)",
            ("CUST001", "Rahul Sharma", "9123400001", "rahul.s@email.com", "Dr. Anjali Mehta", "RX2025001"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Customer (Customer_ID, Customer_Name, Mobile_Number, Email, Doctor_Name, Prescription_Number) VALUES (?, ?, ?, ?, ?, ?)",
            ("CUST002", "Priya Desai", "9123400002", "priya.d@email.com", "Dr. Ramesh Iyer", "RX2025002"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Medicine (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number, Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            ("MED001", "Paracetamol 500mg", "Analgesic", "Cipla", "BATCH001", "2024-01-15", "2027-01-15", 25.0, 200, 20, "SUP001"),
        )
        conn.execute(
            "INSERT OR IGNORE INTO Medicine (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number, Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            ("MED002", "Amoxicillin 250mg", "Antibiotic", "Sun Pharmaceutical", "BATCH002", "2024-03-01", "2027-03-01", 75.5, 150, 15, "SUP002"),
        )
        conn.commit()
    finally:
        conn.close()


initialize_database()


def get_connection():
    """Return a SQLite connection for the local pharmacy database."""
    try:
        connection = _get_sqlite_connection()
        connection.execute("SELECT 1")
        return connection
    except sqlite3.Error as exc:
        print(f"Error connecting to local database: {exc}")
        return None


def execute_query(query, params=None):
    """Execute a SELECT-style query and return the rows as tuples."""
    conn = get_connection()
    if conn:
        try:
            cursor = conn.cursor()
            if params:
                cursor.execute(query, params)
            else:
                cursor.execute(query)
            result = cursor.fetchall()
            if result and isinstance(result[0], sqlite3.Row):
                return [tuple(row) for row in result]
            return result
        except sqlite3.Error as exc:
            print(f"Query Execution Error: {exc}")
            return []
        finally:
            cursor.close()
            conn.close()
    return []


def execute_procedure(proc_name, params):
    """Compatibility wrapper for stored-procedure style calls."""
    return execute_non_query(f"{proc_name} {params}")


def execute_function(func_name, return_type, params):
    """Compatibility wrapper for function-style calls."""
    return None


def execute_non_query(query, params=None):
    """Execute an INSERT/UPDATE/DELETE-style statement."""
    conn = get_connection()
    if conn:
        try:
            cursor = conn.cursor()
            if params:
                cursor.execute(query, params)
            else:
                cursor.execute(query)
            conn.commit()
            return True
        except sqlite3.Error as exc:
            print(f"Execution Error: {exc}")
            conn.rollback()
            return False
        finally:
            cursor.close()
            conn.close()
    return False
