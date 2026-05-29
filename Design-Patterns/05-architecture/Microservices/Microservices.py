"""
Microservices Pattern (05-architecture)
Theme: System structure and boundaries
Structure an application as a collection of loosely coupled, independently deployable services.
"""
from __future__ import annotations

def _run() -> None:
    class OrdersService:
        def create(self, oid: int) -> dict: return {"orderId": oid, "status": "created"}
    class InventoryService:
        def reserve(self, sku: str) -> dict: return {"sku": sku, "reserved": True}
    class HttpClient:
        @staticmethod
        def post(url: str, body: dict) -> dict:
            print(f"[HTTP] POST {url} {body}")
            if "orders" in url: return OrdersService().create(body["orderId"])
            return InventoryService().reserve(body["sku"])
    HttpClient.post("/orders", {"orderId": 1})
    HttpClient.post("/inventory/reserve", {"sku": "WIDGET"})

def main() -> None:
    print("=== Microservices Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
