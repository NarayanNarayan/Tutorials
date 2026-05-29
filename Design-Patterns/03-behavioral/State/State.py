"""
State Pattern (behavioral)
Theme: Notifications and orders
Change order behavior based on order lifecycle state.
"""
from __future__ import annotations
class OrderState:
    def next(self, c: "OrderContext") -> None: raise NotImplementedError
    def name(self) -> str: raise NotImplementedError
class Created(OrderState):
    def next(self, c: "OrderContext") -> None: c.state = Paid()
    def name(self) -> str: return "Created"
class Paid(OrderState):
    def next(self, c: "OrderContext") -> None: c.state = Shipped()
    def name(self) -> str: return "Paid"
class Shipped(OrderState):
    def next(self, c: "OrderContext") -> None: print("Already final state")
    def name(self) -> str: return "Shipped"
class OrderContext:
    def __init__(self) -> None: self.state: OrderState = Created()
    def advance(self) -> None: print(f"State: {self.state.name()}"); self.state.next(self)
def main() -> None:
    print("=== State Demo ===")
    order = OrderContext(); order.advance(); order.advance(); order.advance()
    print("=== Done ===")
if __name__ == "__main__": main()
