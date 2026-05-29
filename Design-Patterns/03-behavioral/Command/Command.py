"""
Command Pattern (behavioral)
Theme: Notifications and orders
Encapsulate order operations as queueable commands.
"""
from __future__ import annotations
class OrderService:
    def place(self, order_id: str) -> None: print(f"Placed order {order_id}")
    def cancel(self, order_id: str) -> None: print(f"Cancelled order {order_id}")
class PlaceOrder:
    def __init__(self, service: OrderService, order_id: str) -> None: self.service = service; self.order_id = order_id
    def execute(self) -> None: self.service.place(self.order_id)
class CancelOrder:
    def __init__(self, service: OrderService, order_id: str) -> None: self.service = service; self.order_id = order_id
    def execute(self) -> None: self.service.cancel(self.order_id)
def main() -> None:
    print("=== Command Demo ===")
    service = OrderService()
    for command in [PlaceOrder(service, "A-100"), CancelOrder(service, "A-099")]: command.execute()
    print("=== Done ===")
if __name__ == "__main__": main()
