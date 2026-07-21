# main.py
import tkinter as tk
from forms.login_form import LoginForm


def main():
    root = tk.Tk()
    root.title("Pharmacy Management System")
    root.geometry("900x650")
    root.minsize(800, 600)
    root.configure(bg="#f4f7fb")
    LoginForm(root)
    root.mainloop()


if __name__ == "__main__":
    main()
