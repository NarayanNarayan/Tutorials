"""
Outbox Pattern (07-integration)
Theme: Legacy and distributed integration
Reliably publish events by writing them to an outbox table in the same DB transaction.
"""
from __future__ import annotations

def _run() -> None:
    class Db:
        orders: list[dict] = []
        outbox: list[dict] = []
        @classmethod
        def tx_save_order(cls, oid: int) -> None:
            cls.orders.append({"id": oid}); cls.outbox.append({"type": "OrderCreated", "id": oid})
            print(f"[DB] order {oid} + outbox event in same tx")
    class Publisher:
        @staticmethod
        def drain() -> None:
            while Db.outbox:
                e = Db.outbox.pop(0); print(f"[Publisher] sent {e['type']} id={e['id']}")
    Db.tx_save_order(10); Publisher.drain()

def main() -> None:
    print("=== Outbox Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
