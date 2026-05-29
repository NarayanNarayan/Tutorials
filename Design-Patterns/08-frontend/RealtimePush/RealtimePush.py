"""
RealtimePush Pattern (08-frontend)
Theme: UI state and data flow
Server pushes updates to clients without polling.
"""
from __future__ import annotations

def _run() -> None:
    class EventStream:
        def __init__(self) -> None: self._subs: list = []
        def subscribe(self, fn) -> None: self._subs.append(fn)
        def push(self, event: dict) -> None:
            print(f"[Stream] push {event}")
            for fn in self._subs: fn(event)
    stream = EventStream()
    stream.subscribe(lambda e: print(f"[Client] SSE received {e['type']}"))
    stream.push({"type": "price_update", "value": 42.5})

def main() -> None:
    print("=== RealtimePush Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
