# forms/customer_form.py
import tkinter as tk
from tkinter import messagebox, ttk
from utils.db_config import execute_non_query, execute_query


class CustomerForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back, bg="#457b9d", fg="white", font=("Helvetica", 10, "bold")).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Customer & Prescription Management", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        # Real-time search filter
        search_frame = tk.Frame(self.frame, bg="#f4f7fb")
        search_frame.pack(pady=(10, 0))
        tk.Label(search_frame, text="Search Customer / Prescription:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).pack(side="left", padx=5)
        self.entry_search = tk.Entry(search_frame, font=("Helvetica", 10), width=30)
        self.entry_search.pack(side="left", padx=5)
        self.entry_search.bind("<KeyRelease>", self.load_data)

        form_frame = tk.Frame(self.frame, bg="#f4f7fb")
        form_frame.pack(pady=15)

        tk.Label(form_frame, text="Customer ID:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=0, column=0, padx=5, pady=5, sticky="e")
        self.entry_id = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_id.grid(row=0, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Customer Name:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=1, column=0, padx=5, pady=5, sticky="e")
        self.entry_name = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_name.grid(row=1, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Mobile Number:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=2, column=0, padx=5, pady=5, sticky="e")
        self.entry_mobile = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_mobile.grid(row=2, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Doctor Name (Optional):", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=3, column=0, padx=5, pady=5, sticky="e")
        self.entry_doc = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_doc.grid(row=3, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Prescription No (Optional):", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=4, column=0, padx=5, pady=5, sticky="e")
        self.entry_presc = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_presc.grid(row=4, column=1, padx=5, pady=5)

        btn_frame = tk.Frame(self.frame, bg="#f4f7fb")
        btn_frame.pack(pady=5)
        tk.Button(btn_frame, text="Add Customer", command=self.add_customer, bg="#2e7d32", fg="white", font=("Helvetica", 9, "bold"), width=14).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Update", command=self.update_customer, bg="#1976d2", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Delete", command=self.delete_customer, bg="#d32f2f", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Clear Form", command=self.clear_form, bg="#757575", fg="white", font=("Helvetica", 9, "bold"), width=12).pack(side="left", padx=5)

        self.tree = ttk.Treeview(self.frame, columns=("ID", "Name", "Mobile", "Doctor", "Prescription"), show="headings", height=8)
        self.tree.heading("ID", text="ID")
        self.tree.heading("Name", text="Customer Name")
        self.tree.heading("Mobile", text="Mobile Number")
        self.tree.heading("Doctor", text="Doctor Name")
        self.tree.heading("Prescription", text="Prescription No.")
        self.tree.column("ID", width=90, anchor="center")
        self.tree.column("Name", width=140, anchor="w")
        self.tree.column("Mobile", width=110, anchor="center")
        self.tree.column("Doctor", width=140, anchor="w")
        self.tree.column("Prescription", width=120, anchor="center")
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
            SELECT Customer_ID, Customer_Name, Mobile_Number, Doctor_Name, Prescription_Number 
            FROM Customer 
            WHERE Customer_Name LIKE ? OR Mobile_Number LIKE ? OR Doctor_Name LIKE ? OR Prescription_Number LIKE ?
            ORDER BY Customer_Name
        """
        result = execute_query(query, (filter_text, filter_text, filter_text, filter_text))
        if result:
            for row in result:
                self.tree.insert("", tk.END, values=row)

    def clear_form(self):
        self.entry_id.delete(0, tk.END)
        self.entry_name.delete(0, tk.END)
        self.entry_mobile.delete(0, tk.END)
        self.entry_doc.delete(0, tk.END)
        self.entry_presc.delete(0, tk.END)

    def get_selected_row(self, event):
        item = self.tree.focus()
        if not item:
            return
        values = self.tree.item(item, "values")
        if not values:
            return
        self.clear_form()
        self.entry_id.insert(0, values[0] if len(values) > 0 and values[0] not in (None, "None") else "")
        self.entry_name.insert(0, values[1] if len(values) > 1 and values[1] not in (None, "None") else "")
        self.entry_mobile.insert(0, values[2] if len(values) > 2 and values[2] not in (None, "None") else "")
        self.entry_doc.insert(0, values[3] if len(values) > 3 and values[3] not in (None, "None") else "")
        self.entry_presc.insert(0, values[4] if len(values) > 4 and values[4] not in (None, "None") else "")

    def add_customer(self):
        cust_id = self.entry_id.get().strip()
        name = self.entry_name.get().strip()
        mobile = self.entry_mobile.get().strip()
        doc = self.entry_doc.get().strip()
        presc = self.entry_presc.get().strip()

        if not cust_id or not name or not mobile:
            messagebox.showerror("Validation Error", "Customer ID, Name, and Mobile Number are mandatory.")
            return

        query = "INSERT INTO Customer (Customer_ID, Customer_Name, Mobile_Number, Doctor_Name, Prescription_Number) VALUES (?, ?, ?, ?, ?)"
        params = (cust_id, name, mobile, doc, presc)

        if execute_non_query(query, params):
            messagebox.showinfo("Success", f"Customer '{name}' registered successfully!")
            self.load_data()
            self.clear_form()
        else:
            messagebox.showerror("Database Exception (-20021)", "Unable to add customer. Customer ID or Mobile Number already exists.")

    def update_customer(self):
        cust_id = self.entry_id.get().strip()
        name = self.entry_name.get().strip()
        mobile = self.entry_mobile.get().strip()
        doc = self.entry_doc.get().strip()
        presc = self.entry_presc.get().strip()

        if not cust_id:
            messagebox.showerror("Validation Error", "Please select a Customer record to update.")
            return

        query = "UPDATE Customer SET Customer_Name = ?, Mobile_Number = ?, Doctor_Name = ?, Prescription_Number = ? WHERE Customer_ID = ?"
        params = (name, mobile, doc, presc, cust_id)
        if execute_non_query(query, params):
            messagebox.showinfo("Success", "Customer record updated successfully.")
            self.load_data()
            self.clear_form()

    def delete_customer(self):
        cust_id = self.entry_id.get().strip()
        if not cust_id:
            messagebox.showerror("Validation Error", "Please select a Customer record to delete.")
            return

        if messagebox.askyesno("Confirm Delete", f"Are you sure you want to delete Customer ID '{cust_id}'?"):
            query = "DELETE FROM Customer WHERE Customer_ID = ?"
            if execute_non_query(query, (cust_id,)):
                messagebox.showinfo("Success", "Customer deleted successfully.")
                self.load_data()
                self.clear_form()
            else:
                messagebox.showerror("Error", "Cannot delete customer associated with existing Sales records.")
