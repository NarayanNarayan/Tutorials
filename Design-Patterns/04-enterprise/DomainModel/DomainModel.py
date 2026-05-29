"""
DomainModel Pattern (04-enterprise)
Theme: Orders, users, and persistence
Use rich domain objects combining data and behavior reflecting business rules.
"""
from __future__ import annotations

def _run() -> None:
    class Line:
        def __init__(self, price: float, qty: int) -> None: self.price, self.qty = price, qty
    class Order:
        def __init__(self, oid: int, lines: list[Line]) -> None: self.id, self.lines = oid, lines
        def calculate_total(self) -> float:
            sub = sum(l.price * l.qty for l in self.lines)
            tax = sub * 0.08
            total = sub + tax
            print(f"[DomainModel] order {self.id} sub={sub:.2f} tax={tax:.2f} total={total:.2f}")
            return total
    Order(7, [Line(10, 2), Line(5, 1)]).calculate_total()

def main() -> None:
    print("=== DomainModel Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
