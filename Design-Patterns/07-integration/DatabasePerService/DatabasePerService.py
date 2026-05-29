"""
DatabasePerService Pattern (07-integration)
Theme: Legacy and distributed integration
Each microservice owns its private database; no direct cross-service DB access.
"""
from __future__ import annotations

def _run() -> None:
    class OrdersDb:
        _data: dict[int, str] = {}
        @classmethod
        def save(cls, oid: int) -> None: cls._data[oid] = "pending"; print(f"[OrdersDB] saved {oid}")
    class InventoryDb:
        _stock: dict[str, int] = {}
        @classmethod
        def reserve(cls, sku: str) -> None: cls._stock[sku] = cls._stock.get(sku, 10) - 1; print(f"[InventoryDB] reserved {sku}")
    OrdersDb.save(1); InventoryDb.reserve("WIDGET")

def main() -> None:
    print("=== DatabasePerService Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
