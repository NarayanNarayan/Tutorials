"""
IdempotentConsumer Pattern (07-integration)
Theme: Legacy and distributed integration
Process the same message multiple times without duplicate side effects.
"""
from __future__ import annotations

def _run() -> None:
    class IdempotentConsumer:
        def __init__(self) -> None: self.seen: set[str] = set()
        def handle(self, msg_id: str, body: str) -> None:
            if msg_id in self.seen:
                print(f"[Consumer] duplicate {msg_id} — skip"); return
            self.seen.add(msg_id); print(f"[Consumer] processed {msg_id}: {body}")
    c = IdempotentConsumer()
    c.handle("m-1", "pay"); c.handle("m-1", "pay")

def main() -> None:
    print("=== IdempotentConsumer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
