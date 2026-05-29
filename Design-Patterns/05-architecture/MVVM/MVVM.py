"""
MVVM Pattern (05-architecture)
Theme: System structure and boundaries
View binds to ViewModel properties; ViewModel exposes Model state for UI.
"""
from __future__ import annotations

def _run() -> None:
    class MockView:
        def bind(self, prop: str, value) -> None: print(f"[View] bind {prop}={value}")
    class LoginViewModel:
        def __init__(self) -> None: self.username, self.is_valid = "", False
        def set_username(self, v: str) -> None:
            self.username = v; self.is_valid = len(v) >= 3
    vm = LoginViewModel(); view = MockView()
    vm.set_username("ada"); view.bind("username", vm.username); view.bind("isValid", vm.is_valid)

def main() -> None:
    print("=== MVVM Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
