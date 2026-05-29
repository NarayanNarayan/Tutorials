"""
Iterator Pattern (behavioral)
Theme: Notifications and orders
Provide custom iteration over an order backlog.
"""
from __future__ import annotations
class OrderBacklog:
    def __init__(self) -> None: self._ids: list[str] = []
    def add(self, order_id: str) -> None: self._ids.append(order_id)
    def __iter__(self):
        for order_id in self._ids: yield order_id
def main() -> None:
    print("=== Iterator Demo ===")
    backlog = OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103")
    for order_id in backlog: print(f"Dispatch {order_id}")
    print("=== Done ===")
if __name__ == "__main__": main()
