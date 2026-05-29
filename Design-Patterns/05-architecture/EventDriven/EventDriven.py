"""
EventDriven Pattern (05-architecture)
Theme: System structure and boundaries
Components communicate by producing and consuming events asynchronously.
"""
from __future__ import annotations

def _run() -> None:
    class EventBus:
        def __init__(self) -> None: self._handlers: dict[str, list] = {}
        def subscribe(self, topic: str, fn) -> None:
            self._handlers.setdefault(topic, []).append(fn)
        def publish(self, topic: str, payload: dict) -> None:
            print(f"[Bus] publish {topic} {payload}")
            for fn in self._handlers.get(topic, []): fn(payload)
    bus = EventBus()
    bus.subscribe("order.placed", lambda p: print(f"[Billing] charge {p['amount']}"))
    bus.subscribe("order.placed", lambda p: print(f"[Email] notify order {p['id']}"))
    bus.publish("order.placed", {"id": 7, "amount": 50})

def main() -> None:
    print("=== EventDriven Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
