"""
MVC Pattern (05-architecture)
Theme: System structure and boundaries
Separate user interaction (Controller), presentation (View), and data (Model).
"""
from __future__ import annotations

def _run() -> None:
    class OrderModel:
        def __init__(self) -> None: self.total = 0.0
        def add(self, v: float) -> None: self.total += v
    class OrderView:
        def render(self, total: float) -> None: print(f"[View] order total=${total:.2f}")
    class OrderController:
        def __init__(self, m: OrderModel, v: OrderView) -> None: self.m, self.v = m, v
        def add_item(self, v: float) -> None:
            self.m.add(v); self.v.render(self.m.total)
    c = OrderController(OrderModel(), OrderView()); c.add_item(25); c.add_item(10)

def main() -> None:
    print("=== MVC Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
