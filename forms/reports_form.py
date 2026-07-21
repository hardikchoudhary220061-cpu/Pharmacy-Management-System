# forms/reports_form.py
import tkinter as tk
from tkinter import ttk
from utils.db_config import execute_query


class ReportsForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Reports", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        btn_frame = tk.Frame(self.frame, bg="#f4f7fb")
        btn_frame.pack(pady=15)

        reports = [
            ("Medicine Availability", self.report_availability),
            ("Expired Medicines", self.report_expired),
            ("Low Stock Alert", self.report_low_stock),
            ("Expiring in 30 Days", self.report_expiring_soon),
            ("Daily Sales", self.report_daily_sales),
            ("Supplier Purchase", self.report_supplier_purchase),
        ]
        for text, cmd in reports:
            tk.Button(btn_frame, text=text, command=cmd, width=22, font=("Helvetica", 10)).pack(side="left", padx=4)

        self.tree_frame = tk.Frame(self.frame, bg="#f4f7fb")
        self.tree_frame.pack(expand=True, fill="both", padx=20, pady=10)

        self.tree = None
        self.lbl_title = tk.Label(self.frame, text="", font=("Helvetica", 13, "bold"), bg="#f4f7fb", fg="#333")
        self.lbl_title.pack(pady=5)

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)

    def _build_tree(self, columns, data, title):
        if self.tree:
            self.tree.destroy()

        self.lbl_title.config(text=title)
        self.tree = ttk.Treeview(self.tree_frame, columns=columns, show="headings", height=12)
        for col in columns:
            self.tree.heading(col, text=col)
            self.tree.column(col, width=120, anchor="center")
        self.tree.pack(expand=True, fill="both")

        if data:
            for row in data:
                self.tree.insert("", tk.END, values=row)
        else:
            self.tree.insert("", tk.END, values=["No records found"] + [""] * (len(columns) - 1))

    def report_availability(self):
        query = "SELECT Medicine_ID, Medicine_Name, Category, Available_Stock, Unit_Price FROM Medicine ORDER BY Medicine_Name"
        result = execute_query(query)
        self._build_tree(("ID", "Name", "Category", "Stock", "Price"), result, "Medicine Availability Report")

    def report_expired(self):
        query = "SELECT Medicine_ID, Medicine_Name, Batch_Number, Expiry_Date, Available_Stock FROM Medicine WHERE Expiry_Date < date('now') ORDER BY Expiry_Date"
        result = execute_query(query)
        self._build_tree(("ID", "Name", "Batch", "Expiry Date", "Stock"), result, "Expired Medicines Report")

    def report_low_stock(self):
        query = "SELECT Medicine_ID, Medicine_Name, Available_Stock, Reorder_Level FROM Medicine WHERE Available_Stock <= Reorder_Level ORDER BY Available_Stock"
        result = execute_query(query)
        self._build_tree(("ID", "Name", "Stock", "Reorder Level"), result, "Low Stock Alert Report")

    def report_expiring_soon(self):
        query = "SELECT Medicine_ID, Medicine_Name, Expiry_Date, Available_Stock FROM Medicine WHERE Expiry_Date BETWEEN date('now') AND date('now', '+30 days') ORDER BY Expiry_Date"
        result = execute_query(query)
        self._build_tree(("ID", "Name", "Expiry Date", "Stock"), result, "Medicines Expiring in Next 30 Days")

    def report_daily_sales(self):
        query = """
            SELECT s.Sale_ID, c.Customer_Name, m.Medicine_Name, s.Quantity_Sold,
                   s.Sale_Date, b.Net_Amount, b.Payment_Status
            FROM Sales s
            JOIN Customer c ON s.Customer_ID = c.Customer_ID
            JOIN Medicine m ON s.Medicine_ID = m.Medicine_ID
            LEFT JOIN Billing b ON s.Sale_ID = b.Sale_ID
            WHERE date(s.Sale_Date) = date('now')
            ORDER BY s.Sale_ID DESC
        """
        result = execute_query(query)
        self._build_tree(("Sale ID", "Customer", "Medicine", "Qty", "Date", "Amount", "Status"), result, "Daily Sales Report")

    def report_supplier_purchase(self):
        query = """
            SELECT s.Supplier_ID, s.Supplier_Name, m.Medicine_ID, m.Medicine_Name, m.Available_Stock, m.Unit_Price
            FROM Supplier s
            JOIN Medicine m ON s.Supplier_ID = m.Supplier_ID
            ORDER BY s.Supplier_Name, m.Medicine_Name
        """
        result = execute_query(query)
        self._build_tree(("Supplier ID", "Supplier", "Med ID", "Medicine", "Stock", "Price"), result, "Supplier Purchase Report")
