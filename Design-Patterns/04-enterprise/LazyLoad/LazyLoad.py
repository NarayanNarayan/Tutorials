"""
LazyLoad Pattern (04-enterprise)
Theme: Orders, users, and persistence
Delay loading of associated data until it is actually accessed.
"""
from __future__ import annotations

def _run() -> None:
    class OrderLinesProxy:
        def __init__(self, oid: int) -> None:
            self.oid, self._lines, self._loaded = oid, None, False
        @property
        def lines(self) -> list[str]:
            if not self._loaded:
                self._lines = [f"item-{self.oid}-A", f"item-{self.oid}-B"]
                self._loaded = True
                print(f"[LazyLoad] loaded lines for order {self.oid}")
            return self._lines or []
    proxy = OrderLinesProxy(42)
    print("[LazyLoad] proxy created, not loaded yet")
    print(f"Count: {len(proxy.lines)}")

def main() -> None:
    print("=== LazyLoad Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
