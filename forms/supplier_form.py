# forms/supplier_form.py
import tkinter as tk
from tkinter import messagebox, ttk
from utils.db_config import execute_non_query, execute_query


class SupplierForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Supplier Management", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        form_frame = tk.Frame(self.frame, bg="#f4f7fb")
        form_frame.pack(pady=20)

        tk.Label(form_frame, text="Supplier ID:", bg="#f4f7fb").grid(row=0, column=0, padx=5, pady=5, sticky="e")
        self.entry_id = tk.Entry(form_frame)
        self.entry_id.grid(row=0, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Name:", bg="#f4f7fb").grid(row=1, column=0, padx=5, pady=5, sticky="e")
        self.entry_name = tk.Entry(form_frame)
        self.entry_name.grid(row=1, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Contact Number:", bg="#f4f7fb").grid(row=2, column=0, padx=5, pady=5, sticky="e")
        self.entry_contact = tk.Entry(form_frame)
        self.entry_contact.grid(row=2, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Email:", bg="#f4f7fb").grid(row=3, column=0, padx=5, pady=5, sticky="e")
        self.entry_email = tk.Entry(form_frame)
        self.entry_email.grid(row=3, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Address:", bg="#f4f7fb").grid(row=4, column=0, padx=5, pady=5, sticky="e")
        self.entry_address = tk.Entry(form_frame)
        self.entry_address.grid(row=4, column=1, padx=5, pady=5)

        btn_frame = tk.Frame(self.frame, bg="#f4f7fb")
        btn_frame.pack(pady=10)
        tk.Button(btn_frame, text="Add", command=self.add_supplier, width=10).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Update", command=self.update_supplier, width=10).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Delete", command=self.delete_supplier, width=10).pack(side="left", padx=5)
        tk.Button(btn_frame, text="Clear", command=self.clear_form, width=10).pack(side="left", padx=5)

        self.tree = ttk.Treeview(self.frame, columns=("ID", "Name", "Contact", "Email", "Address"), show="headings")
        self.tree.heading("ID", text="ID")
        self.tree.heading("Name", text="Name")
        self.tree.heading("Contact", text="Contact")
        self.tree.heading("Email", text="Email")
        self.tree.heading("Address", text="Address")
        self.tree.pack(expand=True, fill="both", padx=20, pady=10)
        self.tree.bind("<ButtonRelease-1>", self.get_selected_row)

        self.load_data()

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)

    def load_data(self):
        for item in self.tree.get_children():
            self.tree.delete(item)
        query = "SELECT Supplier_ID, Supplier_Name, Contact_Number, Email, Address FROM Supplier ORDER BY Supplier_Name"
        result = execute_query(query)
        if result:
            for row in result:
                self.tree.insert("", tk.END, values=row)

    def clear_form(self):
        self.entry_id.delete(0, tk.END)
        self.entry_name.delete(0, tk.END)
        self.entry_contact.delete(0, tk.END)
        self.entry_email.delete(0, tk.END)
        self.entry_address.delete(0, tk.END)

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
        self.entry_contact.insert(0, values[2] if len(values) > 2 and values[2] not in (None, "None") else "")
        self.entry_email.insert(0, values[3] if len(values) > 3 and values[3] not in (None, "None") else "")
        self.entry_address.insert(0, values[4] if len(values) > 4 and values[4] not in (None, "None") else "")

    def add_supplier(self):
        query = "INSERT INTO Supplier (Supplier_ID, Supplier_Name, Contact_Number, Email, Address) VALUES (?, ?, ?, ?, ?)"
        params = (
            self.entry_id.get().strip(),
            self.entry_name.get().strip(),
            self.entry_contact.get().strip(),
            self.entry_email.get().strip(),
            self.entry_address.get().strip(),
        )
        if execute_non_query(query, params):
            messagebox.showinfo("Success", "Supplier Added")
            self.load_data()
            self.clear_form()
        else:
            messagebox.showerror("Error", "Unable to add supplier")

    def update_supplier(self):
        query = "UPDATE Supplier SET Supplier_Name = ?, Contact_Number = ?, Email = ?, Address = ? WHERE Supplier_ID = ?"
        params = (
            self.entry_name.get().strip(),
            self.entry_contact.get().strip(),
            self.entry_email.get().strip(),
            self.entry_address.get().strip(),
            self.entry_id.get().strip(),
        )
        if execute_non_query(query, params):
            messagebox.showinfo("Success", "Supplier Updated")
            self.load_data()
            self.clear_form()

    def delete_supplier(self):
        query = "DELETE FROM Supplier WHERE Supplier_ID = ?"
        params = (self.entry_id.get().strip(),)
        if execute_non_query(query, params):
            messagebox.showinfo("Success", "Supplier Deleted")
            self.load_data()
            self.clear_form()
