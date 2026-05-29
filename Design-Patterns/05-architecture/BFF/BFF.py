"""
BFF Pattern (05-architecture)
Theme: System structure and boundaries
Backend for Frontend — tailor API per client type (web, mobile, IoT).
"""
from __future__ import annotations

def _run() -> None:
    class Services:
        @staticmethod
        def user(id: int) -> dict: return {"id": id, "name": "Ada"}
        @staticmethod
        def orders(uid: int) -> list: return [{"id": 1, "total": 50}]
    class MobileBFF:
        def dashboard(self, uid: int) -> dict:
            u = Services.user(uid); orders = Services.orders(uid)
            agg = {"userName": u["name"], "orderCount": len(orders), "topOrder": orders[0]["total"]}
            print(f"[BFF] mobile dashboard {agg}"); return agg
    MobileBFF().dashboard(1)

def main() -> None:
    print("=== BFF Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
