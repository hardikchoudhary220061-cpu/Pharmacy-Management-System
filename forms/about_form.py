# forms/about_form.py
import tkinter as tk
from tkinter import ttk


class AboutForm:
    def __init__(self, root, username, role):
        self.root = root
        self.username = username
        self.role = role

        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        header = tk.Frame(self.frame, bg="#2f3e46", height=50)
        header.pack(fill="x")
        tk.Button(header, text="Back to Dashboard", command=self.go_back, bg="#457b9d", fg="white", font=("Helvetica", 10, "bold")).pack(side="left", padx=10, pady=10)
        tk.Label(header, text="About Project", font=("Helvetica", 16, "bold"), bg="#2f3e46", fg="white").pack(side="left", padx=10, pady=10)

        content = tk.Frame(self.frame, bg="#ffffff", bd=1, relief="solid")
        content.pack(expand=True, fill="both", padx=30, pady=20)

        title_lbl = tk.Label(content, text="Pharmacy Management System", font=("Helvetica", 18, "bold"), bg="#ffffff", fg="#1d3557")
        title_lbl.pack(pady=(15, 5))

        subtitle = tk.Label(content, text="UG Program in Artificial Intelligence and Data Science | Micro Project Topic No. 10", font=("Helvetica", 11, "italic"), bg="#ffffff", fg="#457b9d")
        subtitle.pack(pady=(0, 15))

        text_area = tk.Text(content, wrap="word", font=("Helvetica", 10), bg="#fafafa", fg="#2b2d42", padx=15, pady=15, relief="flat")
        text_area.pack(expand=True, fill="both", padx=20, pady=10)

        info_text = """📌 PROJECT OVERVIEW
--------------------------------------------------------------------------------
The Pharmacy Management System is designed to automate pharmacy operations including
medicine inventory control, supplier tracking, customer prescription management, billing with
GST/discount calculations, and expiry monitoring.

🛠️ TECHNOLOGIES USED
--------------------------------------------------------------------------------
• Front-End       : Python (Tkinter)
• Back-End        : Database using SQL & PL/SQL (Oracle 21c/23c & SQLite for local runtime)
• Database Architecture: Normalized 3NF Relational Schema with Primary Keys, Foreign Keys,
                    Triggers, Procedures, Functions, Cursors & Exception Handling.

🎯 COURSE OUTCOMES (CO) MAPPED
--------------------------------------------------------------------------------
• CO1: Design relational database schemas with appropriate constraints for real-world applications.
• CO2: Apply SQL commands to create, retrieve, update, and delete database records.
• CO3: Develop PL/SQL programs using procedures, functions, cursors, triggers, and exception handling.
• CO4: Build a database application integrating SQL and PL/SQL to solve real-world problems.

🌱 SUSTAINABLE DEVELOPMENT GOALS (SDGs)
--------------------------------------------------------------------------------
• SDG 3  : Good Health and Well-being (Prevents dispensing of expired drugs).
• SDG 9  : Industry, Innovation & Infrastructure (Automates healthcare management).
• SDG 12 : Responsible Consumption & Production (Monitors stock replenishment & reduces wastage).

⚡ CORE DATABASE FEATURES IMPLEMENTED
--------------------------------------------------------------------------------
1. Procedures : Add_Medicine, Register_Supplier, Register_Customer, Generate_Bill.
2. Functions  : Check_Medicine_Availability, Get_Medicine_Price, Calculate_Discount_Amount, Calculate_Total_Bill.
3. Triggers   : Auto-deduct stock after sale, block sale of expired medicines, enforce minimum stock levels, generate low stock alert.
4. Cursors    : Medicines expiring within next 30 days & Low Stock Alert reports.
5. Exceptions : Invalid Medicine/Customer ID, Expired Medicine, Insufficient Stock, Duplicate Batch Number.
"""
        text_area.insert("1.0", info_text)
        text_area.config(state="disabled")

    def go_back(self):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, self.username, self.role)
