"""
Mediator Pattern (behavioral)
Theme: Notifications and orders
Coordinate order status updates between services.
"""
class OrderMediator:
    def notify(self, sender: str, event: str) -> None:
        if sender == "Payment" and event == "confirmed": print("Notify Warehouse to pack")
        if sender == "Warehouse" and event == "packed": print("Notify Customer via Email")
class PaymentService:
    def __init__(self, mediator: OrderMediator) -> None: self.mediator = mediator
    def confirm(self) -> None: print("Payment confirmed"); self.mediator.notify("Payment", "confirmed")
class WarehouseService:
    def __init__(self, mediator: OrderMediator) -> None: self.mediator = mediator
    def packed(self) -> None: print("Warehouse packed order"); self.mediator.notify("Warehouse", "packed")
def main() -> None:
    print("=== Mediator Demo ===")
    mediator = OrderMediator(); PaymentService(mediator).confirm(); WarehouseService(mediator).packed()
    print("=== Done ===")
if __name__ == "__main__": main()
