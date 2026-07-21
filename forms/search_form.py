# forms/search_form.py
import tkinter as tk
from tkinter import ttk
from utils.db_config import execute_query


class SearchForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back, bg="#457b9d", fg="white", font=("Helvetica", 10, "bold")).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Medicine & Prescription Search", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        notebook = ttk.Notebook(self.frame)
        notebook.pack(expand=True, fill="both", padx=15, pady=10)

        # Tab 1: Medicine Search
        med_tab = tk.Frame(notebook, bg="#f4f7fb")
        notebook.add(med_tab, text=" Search Medicines ")

        med_search_frame = tk.Frame(med_tab, bg="#f4f7fb")
        med_search_frame.pack(pady=10)

        tk.Label(med_search_frame, text="Search Medicine (Name / Category / Batch):", font=("Helvetica", 11), bg="#f4f7fb").pack(side="left", padx=5)
        self.entry_med_search = tk.Entry(med_search_frame, font=("Helvetica", 11), width=30)
        self.entry_med_search.pack(side="left", padx=5)
        self.entry_med_search.bind("<KeyRelease>", self.search_medicines)

        med_cols = ("ID", "Name", "Category", "Batch", "Expiry Date", "Price", "Stock", "Supplier")
        self.tree_med = ttk.Treeview(med_tab, columns=med_cols, show="headings", height=12)
        for col in med_cols:
            self.tree_med.heading(col, text=col)
            self.tree_med.column(col, width=100, anchor="center")
        self.tree_med.pack(expand=True, fill="both", padx=10, pady=10)

        # Tab 2: Prescription Search
        presc_tab = tk.Frame(notebook, bg="#f4f7fb")
        notebook.add(presc_tab, text=" Prescription & Customer Search ")

        presc_search_frame = tk.Frame(presc_tab, bg="#f4f7fb")
        presc_search_frame.pack(pady=10)

        tk.Label(presc_search_frame, text="Search Prescription (Customer / Doctor / RX No / Mobile):", font=("Helvetica", 11), bg="#f4f7fb").pack(side="left", padx=5)
        self.entry_presc_search = tk.Entry(presc_search_frame, font=("Helvetica", 11), width=35)
        self.entry_presc_search.pack(side="left", padx=5)
        self.entry_presc_search.bind("<KeyRelease>", self.search_prescriptions)

        presc_cols = ("Customer ID", "Customer Name", "Mobile", "Doctor Name", "Prescription No", "Reg Date")
        self.tree_presc = ttk.Treeview(presc_tab, columns=presc_cols, show="headings", height=12)
        for col in presc_cols:
            self.tree_presc.heading(col, text=col)
            self.tree_presc.column(col, width=120, anchor="center")
        self.tree_presc.pack(expand=True, fill="both", padx=10, pady=10)

        self.search_medicines()
        self.search_prescriptions()

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)

    def search_medicines(self, event=None):
        query_text = f"%{self.entry_med_search.get().strip()}%"
        for item in self.tree_med.get_children():
            self.tree_med.delete(item)

        sql = """
            SELECT Medicine_ID, Medicine_Name, Category, Batch_Number, Expiry_Date, Unit_Price, Available_Stock, Supplier_ID 
            FROM Medicine 
            WHERE Medicine_Name LIKE ? OR Category LIKE ? OR Batch_Number LIKE ? OR Medicine_ID LIKE ?
            ORDER BY Medicine_Name
        """
        results = execute_query(sql, (query_text, query_text, query_text, query_text))
        if results:
            for row in results:
                self.tree_med.insert("", tk.END, values=row)

    def search_prescriptions(self, event=None):
        query_text = f"%{self.entry_presc_search.get().strip()}%"
        for item in self.tree_presc.get_children():
            self.tree_presc.delete(item)

        sql = """
            SELECT Customer_ID, Customer_Name, Mobile_Number, Doctor_Name, Prescription_Number, Registration_Date 
            FROM Customer 
            WHERE Customer_Name LIKE ? OR Doctor_Name LIKE ? OR Prescription_Number LIKE ? OR Mobile_Number LIKE ?
            ORDER BY Customer_Name
        """
        results = execute_query(sql, (query_text, query_text, query_text, query_text))
        if results:
            for row in results:
                self.tree_presc.insert("", tk.END, values=row)
