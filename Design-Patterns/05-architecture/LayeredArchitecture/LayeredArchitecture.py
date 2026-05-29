"""
LayeredArchitecture Pattern (05-architecture)
Theme: System structure and boundaries
Organize code into horizontal layers with strict dependency direction.
"""
from __future__ import annotations

def _run() -> None:
    class DataLayer:
        def get_user(self, i: int) -> str: return f"user-{i}"
    class ServiceLayer:
        def __init__(self, data: DataLayer) -> None: self.data = data
        def greet(self, i: int) -> str: return f"Hello, {self.data.get_user(i)}"
    class PresentationLayer:
        def __init__(self, svc: ServiceLayer) -> None: self.svc = svc
        def show(self, i: int) -> None: print(f"[Presentation] {self.svc.greet(i)}")
    PresentationLayer(ServiceLayer(DataLayer())).show(1)

def main() -> None:
    print("=== LayeredArchitecture Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
