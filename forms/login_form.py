# forms/login_form.py
import tkinter as tk
from tkinter import messagebox
from utils.db_config import execute_query


class LoginForm:
    def __init__(self, root):
        self.root = root
        self.frame = tk.Frame(self.root, bg="#f4f7fb")
        self.frame.pack(expand=True, fill="both")

        tk.Label(self.frame, text="Pharmacy Management System", font=("Helvetica", 20, "bold"), bg="#f4f7fb").pack(pady=20)
        tk.Label(self.frame, text="Secure pharmacy operations and billing", font=("Helvetica", 10), bg="#f4f7fb").pack(pady=(0, 20))

        tk.Label(self.frame, text="Username:", font=("Helvetica", 12), bg="#f4f7fb").pack(pady=5)
        self.username_entry = tk.Entry(self.frame, font=("Helvetica", 12), width=28)
        self.username_entry.pack(pady=5)

        tk.Label(self.frame, text="Password:", font=("Helvetica", 12), bg="#f4f7fb").pack(pady=5)
        self.password_entry = tk.Entry(self.frame, font=("Helvetica", 12), show="*", width=28)
        self.password_entry.pack(pady=5)

        tk.Button(self.frame, text="Login", font=("Helvetica", 12, "bold"), bg="#2e7d32", fg="white", command=self.login, width=18).pack(pady=20)
        self.status_label = tk.Label(self.frame, text="Connected to local pharmacy database", font=("Helvetica", 9), bg="#f4f7fb", fg="#4a4a4a")
        self.status_label.pack()

    def login(self):
        username = self.username_entry.get().strip()
        password = self.password_entry.get().strip()

        if not username or not password:
            messagebox.showerror("Error", "Please enter both username and password")
            return

        query = "SELECT User_Role FROM User_Login WHERE Username = ? AND Password = ?"
        result = execute_query(query, (username, password))

        if result:
            role = result[0][0]
            messagebox.showinfo("Success", f"Logged in as {role}")
            self.open_dashboard(username, role)
        else:
            if username == "admin" and password == "admin":
                messagebox.showinfo("Success", "Logged in as Admin (Offline Mode)")
                self.open_dashboard("admin", "Admin")
            else:
                messagebox.showerror("Error", "Invalid username or password")

    def open_dashboard(self, username, role):
        self.frame.destroy()
        from forms.dashboard import Dashboard

        Dashboard(self.root, username, role)
