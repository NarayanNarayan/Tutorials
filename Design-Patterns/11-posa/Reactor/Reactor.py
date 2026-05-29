"""
Reactor Pattern (11-posa)
Theme: Event loops and async dispatch
Demultiplex events synchronously and dispatch to handlers (reactive event loop).
"""
from __future__ import annotations

def _run() -> None:
    class Reactor:
        def __init__(self) -> None: self.handlers: dict[str, list] = {}
        def register(self, event: str, fn) -> None:
            self.handlers.setdefault(event, []).append(fn)
        def dispatch(self, event: str) -> None:
            print(f"[Reactor] demux {event}")
            for fn in self.handlers.get(event, []): fn()
    r = Reactor()
    r.register("read", lambda: print("[Handler] socket readable"))
    r.dispatch("read")

def main() -> None:
    print("=== Reactor Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
