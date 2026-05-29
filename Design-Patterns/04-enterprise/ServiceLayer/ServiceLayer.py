"""
ServiceLayer Pattern (04-enterprise)
Theme: Orders, users, and persistence
Define an application's boundary and set of available operations as a layer of services.
"""
from __future__ import annotations

def _run() -> None:
    class OrderRepo:
        def save(self, oid: int, total: float) -> None: print(f"[Repo] saved order {oid} ${total}")
    class Order:
        def __init__(self, oid: int, items: list[float]) -> None: self.id, self.items = oid, items
        def total(self) -> float: return sum(self.items)
    class OrderService:
        def __init__(self, repo: OrderRepo) -> None: self.repo = repo
        def place(self, order: Order) -> None:
            t = order.total()
            print(f"[ServiceLayer] place order {order.id} total={t}")
            self.repo.save(order.id, t)
    svc = OrderService(OrderRepo()); svc.place(Order(10, [9.5, 4.0]))

def main() -> None:
    print("=== ServiceLayer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
