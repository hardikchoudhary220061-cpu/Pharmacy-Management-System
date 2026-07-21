# forms/dashboard.py
import tkinter as tk
from tkinter import messagebox
from forms.medicine_form import MedicineForm
from forms.supplier_form import SupplierForm
from forms.customer_form import CustomerForm
from forms.billing_form import BillingForm
from forms.reports_form import ReportsForm
from forms.search_form import SearchForm
from forms.about_form import AboutForm


class Dashboard:
    def __init__(self, root, username, role):
        self.root = root
        self.root.geometry("900x650")
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#1d3557", height=70)
        header.pack(fill="x")

        tk.Label(
            header,
            text="Pharmacy Database Management System",
            font=("Helvetica", 18, "bold"),
            bg="#1d3557",
            fg="white"
        ).pack(pady=(12, 2))

        tk.Label(
            header,
            text=f"Logged in as: {self.username} ({self.role}) | Database Status: Connected",
            font=("Helvetica", 9),
            bg="#1d3557",
            fg="#a8dadc"
        ).pack(pady=(0, 10))

        grid_container = tk.Frame(self.frame, bg="#f4f7fb")
        grid_container.pack(expand=True, pady=20)

        buttons = [
            ("💊 Medicine Inventory", self.open_medicine, "#457b9d"),
            ("🚚 Suppliers", self.open_supplier, "#1d3557"),
            ("👥 Customers & Prescriptions", self.open_customer, "#2a9d8f"),
            ("💳 Sales & Billing", self.open_billing, "#2e7d32"),
            ("🔍 Medicine & RX Search", self.open_search, "#e76f51"),
            ("📊 Reports & Analytics", self.open_reports, "#6a4c93"),
            ("ℹ️ About Project", self.open_about, "#4a5568"),
            ("🚪 Logout", self.logout, "#c53030")
        ]

        row = 0
        col = 0
        for text, command, color in buttons:
            btn = tk.Button(
                grid_container,
                text=text,
                font=("Helvetica", 12, "bold"),
                bg=color,
                fg="white",
                width=24,
                height=2,
                bd=0,
                cursor="hand2",
                activebackground="#333333",
                activeforeground="white",
                command=command
            )
            btn.grid(row=row, column=col, padx=15, pady=12)
            col += 1
            if col > 1:
                col = 0
                row += 1

    def clear_dashboard(self):
        self.frame.destroy()

    def open_medicine(self):
        self.clear_dashboard()
        MedicineForm(self.root, self.username, self.role)

    def open_supplier(self):
        self.clear_dashboard()
        SupplierForm(self.root, self.username, self.role)

    def open_customer(self):
        self.clear_dashboard()
        CustomerForm(self.root, self.username, self.role)

    def open_billing(self):
        self.clear_dashboard()
        BillingForm(self.root, self.username, self.role)

    def open_search(self):
        self.clear_dashboard()
        SearchForm(self.root, self.username, self.role)

    def open_reports(self):
        self.clear_dashboard()
        ReportsForm(self.root, self.username, self.role)

    def open_about(self):
        self.clear_dashboard()
        AboutForm(self.root, self.username, self.role)

    def logout(self):
        if messagebox.askyesno("Logout Confirmation", "Are you sure you want to log out of the system?"):
            self.clear_dashboard()
            from forms.login_form import LoginForm

            LoginForm(self.root)
