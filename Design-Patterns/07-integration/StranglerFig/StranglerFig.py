"""
StranglerFig Pattern (07-integration)
Theme: Legacy and distributed integration
Incrementally replace legacy system by routing traffic to new implementation.
"""
from __future__ import annotations

def _run() -> None:
    import random
    random.seed(7)
    class Router:
        def __init__(self, new_pct: int) -> None: self.new_pct = new_pct
        def handle(self, req: str) -> None:
            use_new = random.randint(1, 100) <= self.new_pct
            impl = "NEW" if use_new else "LEGACY"
            print(f"[Strangler] {req} -> {impl} implementation")
    Router(30).handle("/checkout"); Router(30).handle("/checkout")

def main() -> None:
    print("=== StranglerFig Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
