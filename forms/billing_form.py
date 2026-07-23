# forms/billing_form.py
import random
import tkinter as tk
from datetime import date, datetime
from tkinter import messagebox, ttk
from utils.db_config import execute_non_query, execute_query


class BillingForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back, bg="#457b9d", fg="white", font=("Helvetica", 10, "bold")).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="Sales & Billing Management", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        form_frame = tk.Frame(self.frame, bg="#f4f7fb")
        form_frame.pack(pady=10)

        tk.Label(form_frame, text="Customer ID:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=0, column=0, padx=5, pady=5, sticky="e")
        self.entry_cust = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_cust.grid(row=0, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Medicine ID:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=1, column=0, padx=5, pady=5, sticky="e")
        self.entry_med = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_med.grid(row=1, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Quantity:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=2, column=0, padx=5, pady=5, sticky="e")
        self.entry_qty = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_qty.grid(row=2, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Discount %:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=3, column=0, padx=5, pady=5, sticky="e")
        self.entry_disc = tk.Entry(form_frame, font=("Helvetica", 10))
        self.entry_disc.insert(0, "0")
        self.entry_disc.grid(row=3, column=1, padx=5, pady=5)

        tk.Label(form_frame, text="Payment Mode:", bg="#f4f7fb", font=("Helvetica", 10, "bold")).grid(row=4, column=0, padx=5, pady=5, sticky="e")
        self.cmb_mode = ttk.Combobox(form_frame, values=["Cash", "Card", "UPI"], font=("Helvetica", 10))
        self.cmb_mode.current(0)
        self.cmb_mode.grid(row=4, column=1, padx=5, pady=5)

        btn_frame = tk.Frame(self.frame, bg="#f4f7fb")
        btn_frame.pack(pady=10)
        tk.Button(btn_frame, text="Process Sale & Generate Bill", command=self.process_sale, bg="#2e7d32", fg="white", font=("Helvetica", 11, "bold"), width=26).pack(side="left", padx=5)

        cols = ("Bill ID", "Sale ID", "Customer ID", "Medicine ID", "Qty", "Total", "Net Amount", "Mode", "Status")
        self.tree = ttk.Treeview(self.frame, columns=cols, show="headings", height=9)
        for col in cols:
            self.tree.heading(col, text=col)
            self.tree.column(col, width=90, anchor="center")
        self.tree.pack(expand=True, fill="both", padx=20, pady=10)

        self.load_data()

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)

    def load_data(self):
        for item in self.tree.get_children():
            self.tree.delete(item)
        query = """
            SELECT b.Bill_ID, b.Sale_ID, s.Customer_ID, s.Medicine_ID, s.Quantity_Sold, 
                   b.Total_Amount, b.Net_Amount, b.Payment_Mode, b.Payment_Status 
            FROM Billing b 
            JOIN Sales s ON b.Sale_ID = s.Sale_ID 
            ORDER BY b.Bill_ID DESC
        """
        result = execute_query(query)
        if result:
            for row in result:
                self.tree.insert("", tk.END, values=row)

    def process_sale(self):
        cust_id = self.entry_cust.get().strip()
        med_id = self.entry_med.get().strip()
        qty_text = self.entry_qty.get().strip()
        disc_text = self.entry_disc.get().strip() or "0"
        mode = self.cmb_mode.get() or "Cash"

        if not cust_id or not med_id or not qty_text:
            messagebox.showerror("Validation Error", "Customer ID, Medicine ID, and Quantity are required.")
            return

        try:
            qty = int(qty_text)
            discount = float(disc_text)
            if qty <= 0:
                raise ValueError
            if discount < 0 or discount > 100:
                messagebox.showerror("Validation Error", "Discount percent must be between 0 and 100.")
                return
        except ValueError:
            messagebox.showerror("Validation Error", "Quantity must be a positive integer and discount must be numeric.")
            return

        # Validate Customer existence
        cust_check = execute_query("SELECT Customer_Name FROM Customer WHERE Customer_ID = ?", (cust_id,))
        if not cust_check:
            messagebox.showerror("Database Exception", f"Invalid Customer ID: '{cust_id}'. Customer does not exist.")
            return

        # Validate Medicine existence, stock, and expiry date
        med_result = execute_query(
            "SELECT Available_Stock, Unit_Price, Expiry_Date, Medicine_Name FROM Medicine WHERE Medicine_ID = ?", (med_id,)
        )
        if not med_result:
            messagebox.showerror("Database Exception", f"Invalid Medicine ID: '{med_id}'. Medicine does not exist.")
            return

        available_stock, unit_price, expiry_date, med_name = med_result[0]

        # Trigger Rule 1: Prevent sale of expired medicine
        if expiry_date:
            try:
                if isinstance(expiry_date, str):
                    exp_dt = datetime.strptime(expiry_date, "%Y-%m-%d").date()
                elif isinstance(expiry_date, date):
                    exp_dt = expiry_date
                else:
                    exp_dt = None

                if exp_dt and exp_dt < datetime.now().date():
                    messagebox.showerror("PL/SQL Exception (-20001)", f"Cannot sell expired medicine: '{med_name}'\nExpired on: {expiry_date}")
                    return
            except (ValueError, TypeError):
                pass

        # Trigger Rule 2: Prevent sale when stock is insufficient
        if available_stock < qty:
            messagebox.showerror(
                "PL/SQL Exception (-20002)",
                f"Insufficient stock for '{med_name}'.\nAvailable Stock: {available_stock}\nRequested Quantity: {qty}"
            )
            return

        sale_id = "SAL" + str(random.randint(10000, 99999))
        bill_id = "BILL" + str(random.randint(10000, 99999))

        # Record Sale - the trg_before_sale trigger in the database checks
        # expiry/stock and deducts Available_Stock automatically, so this
        # app no longer duplicates that logic with a manual UPDATE.
        if not execute_non_query(
            "INSERT INTO Sales (Sale_ID, Customer_ID, Medicine_ID, Quantity_Sold) VALUES (?, ?, ?, ?)",
            (sale_id, cust_id, med_id, qty)
        ):
            messagebox.showerror("Error", "Failed to record sale transaction. (The database trigger may have blocked it - check for expired stock or insufficient quantity.)")
            return

        unit_price = float(unit_price)
        total_amount = round(unit_price * qty, 2)
        discount_amount = round(total_amount * (discount / 100), 2)
        gst_amount = round((total_amount - discount_amount) * 0.18, 2)
        net_amount = round(total_amount - discount_amount + gst_amount, 2)

        # Generate Bill
        if not execute_non_query(
            """INSERT INTO Billing (Bill_ID, Sale_ID, Total_Amount, GST_Percent, GST_Amount, 
                                    Discount_Percent, Discount_Amount, Net_Amount, Payment_Mode, Payment_Status) 
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
            (bill_id, sale_id, total_amount, 18.0, gst_amount, discount, discount_amount, net_amount, mode, "Paid"),
        ):
            messagebox.showerror("Error", "Failed to generate billing record.")
            return

        messagebox.showinfo("Success", f"Sale Completed & Bill Generated!\n\nBill ID: {bill_id}\nMedicine: {med_name}\nNet Amount: ₹{net_amount:.2f}")
        self.load_data()

