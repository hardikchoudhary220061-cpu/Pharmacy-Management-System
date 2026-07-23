# forms/medicine_form.py
import tkinter as tk
from datetime import datetime
from tkinter import messagebox, ttk
from utils.db_config import execute_non_query, execute_query


class MedicineForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back, bg="#457b9d", fg="white", font=("Helvetica", 10, "bold")).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Medicine Inventory Management", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        # Quick Filter Search
        search_frame = tk.Frame(self.frame, bg="#f4f7fb")
        search_frame.pack(pady=(10, 0))
        tk.Label(search_frame, text="Filter Inventory (Name/Category):", bg="#f4f7fb", font=("Helvetica", 10, "bold")).pack(side="left", padx=5)
        self.entry_search = tk.Entry(search_frame, font=("Helvetica", 10), width=25)
        self.entry_search.pack(side="left", padx=5)
        self.entry_search.bind("<KeyRelease>", self.load_data)

        form_frame = tk.Frame(self.frame, bg="#f4f7fb")
        form_frame.pack(pady=10)

        fields = [
            ("Medicine ID:", 0, 0), ("Name:", 0, 2),
            ("Category:", 1, 0), ("Manufacturer:", 1, 2),
            ("Batch No:", 2, 0), ("Mfg Date (YYYY-MM-DD):", 2, 2),
            ("Exp Date (YYYY-MM-DD):", 3, 0), ("Unit Price:", 3, 2),
            ("Stock:", 4, 0), ("Reorder Level:", 4, 2),
            ("Supplier ID:", 5, 0)
        ]

        self.entries = {}
        for text, r, c in fields:
            tk.Label(form_frame, text=text, bg="#f4f7fb", font=("Helvetica", 9, "bold")).grid(row=r, column=c, padx=5, pady=4, sticky="e")
            ent = tk.Entry(form_frame, font=("Helvetica", 9))
            ent.grid(row=r, column=c + 1, padx=5, pady=4)
            self.entries[text] = ent

        btn_frame = tk.Frame(self.frame, bg="#f4f7fb")
        btn_frame.pack(pady=5)
        tk.Button(btn_frame, text="Add Medicine", command=self.add_med, bg="#2e7d32", fg="white", font=("Helvetica", 9, "bold"), width=14).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Update", command=self.update_med, bg="#1976d2", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Delete", command=self.delete_med, bg="#d32f2f", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Clear Form", command=self.clear_form, bg="#757575", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)

        cols = ("ID", "Name", "Category", "Batch", "Exp Date", "Price", "Stock", "Supplier")
        self.tree = ttk.Treeview(self.frame, columns=cols, show="headings", height=8)
        for col in cols:
            self.tree.heading(col, text=col)
            self.tree.column(col, width=95, anchor="center")
        self.tree.pack(expand=True, fill="both", padx=20, pady=10)
        self.tree.bind("<ButtonRelease-1>", self.get_selected_row)

        self.load_data()

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)

    def load_data(self, event=None):
        filter_text = f"%{self.entry_search.get().strip()}%"
        for item in self.tree.get_children():
            self.tree.delete(item)

        query = """
            SELECT Medicine_ID, Medicine_Name, Category, Batch_Number, Expiry_Date, Unit_Price, Available_Stock, Supplier_ID 
            FROM Medicine 
            WHERE Medicine_Name LIKE ? OR Category LIKE ? OR Medicine_ID LIKE ?
            ORDER BY Medicine_Name
        """
        result = execute_query(query, (filter_text, filter_text, filter_text))
        if result:
            for row in result:
                self.tree.insert("", tk.END, values=row)

    def clear_form(self):
        for ent in self.entries.values():
            ent.delete(0, tk.END)

    def get_selected_row(self, event):
        item = self.tree.focus()
        if not item:
            return
        values = self.tree.item(item, "values")
        if not values:
            return
        self.clear_form()
        self.entries["Medicine ID:"].insert(0, values[0] if len(values) > 0 and values[0] not in (None, "None") else "")
        self.entries["Name:"].insert(0, values[1] if len(values) > 1 and values[1] not in (None, "None") else "")
        self.entries["Category:"].insert(0, values[2] if len(values) > 2 and values[2] not in (None, "None") else "")
        self.entries["Batch No:"].insert(0, values[3] if len(values) > 3 and values[3] not in (None, "None") else "")
        self.entries["Exp Date (YYYY-MM-DD):"].insert(0, values[4] if len(values) > 4 and values[4] not in (None, "None") else "")
        self.entries["Unit Price:"].insert(0, values[5] if len(values) > 5 and values[5] not in (None, "None") else "")
        self.entries["Stock:"].insert(0, values[6] if len(values) > 6 and values[6] not in (None, "None") else "")
        self.entries["Supplier ID:"].insert(0, values[7] if len(values) > 7 and values[7] not in (None, "None") else "")

    def add_med(self):
        med_id = self.entries["Medicine ID:"].get().strip()
        name = self.entries["Name:"].get().strip()
        category = self.entries["Category:"].get().strip()
        mfr = self.entries["Manufacturer:"].get().strip()
        batch = self.entries["Batch No:"].get().strip()
        mfg = self.entries["Mfg Date (YYYY-MM-DD):"].get().strip() or "2024-01-01"
        exp = self.entries["Exp Date (YYYY-MM-DD):"].get().strip() or "2027-01-01"
        price_str = self.entries["Unit Price:"].get().strip() or "0"
        stock_str = self.entries["Stock:"].get().strip() or "0"
        reorder_str = self.entries["Reorder Level:"].get().strip() or "10"
        sup_id = self.entries["Supplier ID:"].get().strip()

        if not med_id or not name or not batch or not sup_id:
            messagebox.showerror("Validation Error", "Medicine ID, Name, Batch No, and Supplier ID are mandatory.")
            return

        try:
            price = float(price_str)
            stock = int(stock_str)
            reorder = int(reorder_str)
            if price <= 0:
                messagebox.showerror("Validation Error", "Unit Price must be greater than zero.")
                return
            if stock < 0:
                messagebox.showerror("Validation Error", "Stock cannot be negative.")
                return
        except ValueError:
            messagebox.showerror("Validation Error", "Unit Price and Stock must be valid numbers.")
            return

        # Validate Supplier exists
        sup_check = execute_query("SELECT Supplier_Name FROM Supplier WHERE Supplier_ID = ?", (sup_id,))
        if not sup_check:
            messagebox.showerror("Database Exception (-20033)", f"Invalid Supplier ID: '{sup_id}'. Supplier does not exist.")
            return

        query = """
            INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Manufacturer, Batch_Number, 
                                  Manufacturing_Date, Expiry_Date, Unit_Price, Available_Stock, Reorder_Level, Supplier_ID) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """
        params = (med_id, name, category, mfr, batch, mfg, exp, price, stock, reorder, sup_id)

        if execute_non_query(query, params):
            messagebox.showinfo("Success", f"Medicine '{name}' successfully added to inventory!")
            self.load_data()
            self.clear_form()
        else:
            messagebox.showerror("Database Exception (-20034)", "Unable to add medicine. Check for duplicate Medicine ID or Batch Number.")

    def update_med(self):
        med_id = self.entries["Medicine ID:"].get().strip()
        name = self.entries["Name:"].get().strip()
        price_str = self.entries["Unit Price:"].get().strip() or "0"
        stock_str = self.entries["Stock:"].get().strip() or "0"
        exp = self.entries["Exp Date (YYYY-MM-DD):"].get().strip() or "2027-01-01"

        if not med_id:
            messagebox.showerror("Validation Error", "Please select a Medicine record to update.")
            return

        try:
            price = float(price_str)
            stock = int(stock_str)
        except ValueError:
            messagebox.showerror("Validation Error", "Price and Stock must be valid numeric values.")
            return

        query = "UPDATE Medicine SET Medicine_Name = ?, Unit_Price = ?, Available_Stock = ?, Expiry_Date = ? WHERE Medicine_ID = ?"
        params = (name, price, stock, exp, med_id)
        if execute_non_query(query, params):
            messagebox.showinfo("Success", "Medicine record updated successfully.")
            self.load_data()
            self.clear_form()

    def delete_med(self):
        med_id = self.entries["Medicine ID:"].get().strip()
        if not med_id:
            messagebox.showerror("Validation Error", "Please select a Medicine record to delete.")
            return

        if messagebox.askyesno("Confirm Delete", f"Are you sure you want to delete Medicine ID '{med_id}'?"):
            query = "DELETE FROM Medicine WHERE Medicine_ID = ?"
            if execute_non_query(query, (med_id,)):
                messagebox.showinfo("Success", "Medicine deleted successfully.")
                self.load_data()
                self.clear_form()
            else:
                messagebox.showerror("Error", "Cannot delete medicine associated with existing Sales records.")
