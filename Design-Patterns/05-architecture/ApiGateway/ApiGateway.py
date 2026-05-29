"""
ApiGateway Pattern (05-architecture)
Theme: System structure and boundaries
Single entry point routing client requests to appropriate backend services.
"""
from __future__ import annotations

def _run() -> None:
    class Backend:
        @staticmethod
        def users() -> str: return "users-service"
        @staticmethod
        def orders() -> str: return "orders-service"
    class ApiGateway:
        def route(self, path: str) -> str:
            if path.startswith("/users"): out = Backend.users()
            elif path.startswith("/orders"): out = Backend.orders()
            else: out = "404"
            print(f"[Gateway] {path} -> {out}"); return out
    gw = ApiGateway(); gw.route("/users/1"); gw.route("/orders/5")

def main() -> None:
    print("=== ApiGateway Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
