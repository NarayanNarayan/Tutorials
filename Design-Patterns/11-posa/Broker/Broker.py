"""
Broker Pattern (11-posa)
Theme: Event loops and async dispatch
Decouple clients and servers by routing requests through an intermediary.
"""
from __future__ import annotations

def _run() -> None:
    class Broker:
        def __init__(self) -> None: self.services: dict = {}
        def register(self, name: str, svc) -> None: self.services[name] = svc
        def call(self, name: str, arg: str) -> str:
            print(f"[Broker] route -> {name}"); return self.services[name].handle(arg)
    class EchoService:
        def handle(self, msg: str) -> str: return f"echo:{msg}"
    b = Broker(); b.register("echo", EchoService())
    print(f"[Client] {b.call('echo', 'hi')}")

def main() -> None:
    print("=== Broker Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
