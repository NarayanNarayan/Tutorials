"""
Hexagonal Pattern (05-architecture)
Theme: System structure and boundaries
Isolate core application logic from external systems via ports and adapters.
"""
from __future__ import annotations

def _run() -> None:
    class UserPort:
        def find(self, i: int) -> str: raise NotImplementedError
    class InMemoryAdapter(UserPort):
        def find(self, i: int) -> str:
            print(f"[Adapter] in-memory find({i})"); return "Ada"
    class ApiService:
        def __init__(self, port: UserPort) -> None: self.port = port
        def handle(self, i: int) -> None: print(f"[API] user={self.port.find(i)}")
    svc = ApiService(InMemoryAdapter()); svc.handle(1)

def main() -> None:
    print("=== Hexagonal Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
