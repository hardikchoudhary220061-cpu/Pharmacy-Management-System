# utils/db_config.py  (MySQL version)
# Requires: pip install mysql-connector-python
# pyrefly: ignore [missing-import]
import mysql.connector
# pyrefly: ignore [missing-import]
from mysql.connector import Error

DB_USER = "pharmacy_admin"
DB_PASSWORD = "Pharmacy123"   # <-- set your real MySQL password
DB_HOST = "localhost"
DB_PORT = 3306
DB_NAME = "pharmacy_db"


def initialize_database():
    """Compatibility no-op for MySQL database initialization."""
    pass


def get_connection():
    """Return a MySQL connection, or None if it fails."""
    try:
        return mysql.connector.connect(
            host=DB_HOST,
            port=DB_PORT,
            user=DB_USER,
            password=DB_PASSWORD,
            database=DB_NAME,
        )
    except Error as exc:
        print(f"Error connecting to MySQL database: {exc}")
        return None


def _to_mysql_params(query):
    """The rest of the app was written for SQLite's '?' placeholders.
    mysql-connector uses '%s' - convert automatically so no form files
    need to change."""
    return query.replace("?", "%s")


def execute_query(query, params=None):
    """Execute a SELECT-style query and return rows as tuples."""
    conn = get_connection()
    if not conn:
        return []
    cursor = None
    try:
        cursor = conn.cursor()
        cursor.execute(_to_mysql_params(query), params or ())
        return cursor.fetchall()
    except Error as exc:
        print(f"Query Execution Error: {exc}")
        return []
    finally:
        if cursor:
            cursor.close()
        conn.close()


def execute_non_query(query, params=None):
    """Execute an INSERT/UPDATE/DELETE-style statement."""
    conn = get_connection()
    if not conn:
        return False
    cursor = None
    try:
        cursor = conn.cursor()
        cursor.execute(_to_mysql_params(query), params or ())
        conn.commit()
        return True
    except Error as exc:
        print(f"Execution Error: {exc}")
        conn.rollback()
        return False
    finally:
        if cursor:
            cursor.close()
        conn.close()


def execute_procedure(proc_name, params=()):
    """Call a stored procedure created in 02_plsql_mysql.sql
    e.g. execute_procedure('Register_Supplier', (sup_id, name, contact, email, addr, city, state))"""
    conn = get_connection()
    if not conn:
        return False
    cursor = None
    try:
        cursor = conn.cursor()
        cursor.callproc(proc_name, params)
        conn.commit()
        return True
    except Error as exc:
        print(f"Procedure Execution Error: {exc}")
        conn.rollback()
        return False
    finally:
        if cursor:
            cursor.close()
        conn.close()


def execute_function(func_name, return_type, params=()):
    """Call a stored function created in 02_plsql_mysql.sql
    e.g. execute_function('Check_Medicine_Availability', int, (med_id,))"""
    conn = get_connection()
    if not conn:
        return None
    cursor = None
    try:
        cursor = conn.cursor()
        placeholders = ", ".join(["%s"] * len(params))
        cursor.execute(f"SELECT {func_name}({placeholders})", params)
        result = cursor.fetchone()
        return result[0] if result else None
    except Error as exc:
        print(f"Function Execution Error: {exc}")
        return None
    finally:
        if cursor:
            cursor.close()
        conn.close()

