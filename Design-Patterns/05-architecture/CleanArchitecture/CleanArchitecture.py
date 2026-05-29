"""
CleanArchitecture Pattern (05-architecture)
Theme: System structure and boundaries
Dependency rule: source code dependencies point inward toward entities.
"""
from __future__ import annotations

def _run() -> None:
    class OrderEntity:
        def __init__(self, i: int) -> None: self.id = i
    class OrderGateway:
        def save(self, o: OrderEntity) -> None: print(f"[Gateway] persisted order {o.id}")
    class PlaceOrderUseCase:
        def __init__(self, gw: OrderGateway) -> None: self.gw = gw
        def execute(self, oid: int) -> None:
            o = OrderEntity(oid); print(f"[UseCase] place order {oid}"); self.gw.save(o)
    PlaceOrderUseCase(OrderGateway()).execute(5)

def main() -> None:
    print("=== CleanArchitecture Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
