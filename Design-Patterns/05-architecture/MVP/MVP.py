"""
MVP Pattern (05-architecture)
Theme: System structure and boundaries
View is passive; Presenter handles all UI logic and updates the View.
"""
from __future__ import annotations

def _run() -> None:
    class PassiveView:
        def show(self, msg: str) -> None: print(f"[View] {msg}")
    class LoginPresenter:
        def __init__(self, view: PassiveView) -> None: self.view = view
        def login(self, user: str, pwd: str) -> None:
            ok = user == "ada" and pwd == "secret"
            self.view.show("OK" if ok else "Invalid credentials")
    LoginPresenter(PassiveView()).login("ada", "secret")

def main() -> None:
    print("=== MVP Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
