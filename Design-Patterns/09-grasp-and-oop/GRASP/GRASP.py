"""
GRASP Pattern (09-grasp-and-oop)
Theme: Responsibility and composition
General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.
"""
from __future__ import annotations

def _run() -> None:
    class Order:
        def __init__(self, lines: list[tuple[float, int]]) -> None: self.lines = lines
        def total(self) -> float:
            return sum(p * q for p, q in self.lines)
    class OrderController:
        def checkout(self, order: Order) -> None:
            print(f"[Controller] checkout total=${order.total():.2f}")
    OrderController().checkout(Order([(10, 2), (5, 1)]))

def main() -> None:
    print("=== GRASP Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
