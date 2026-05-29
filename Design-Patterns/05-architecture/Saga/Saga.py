"""
Saga Pattern (05-architecture)
Theme: System structure and boundaries
Manage distributed transactions as a sequence of local transactions with compensations.
"""
from __future__ import annotations

def _run() -> None:
    class OrderSaga:
        def __init__(self) -> None: self.steps: list[str] = []
        def run(self) -> None:
            try:
                self._reserve_inventory(); self._charge_payment(); self._confirm()
            except Exception:
                print("[Saga] failure — compensating"); self._release_inventory()
        def _reserve_inventory(self) -> None: print("[Saga] reserve inventory"); self.steps.append("reserve")
        def _charge_payment(self) -> None:
            if "reserve" not in self.steps: raise RuntimeError("no reserve")
            print("[Saga] charge payment (fail)"); raise RuntimeError("payment declined")
        def _confirm(self) -> None: print("[Saga] confirm order")
        def _release_inventory(self) -> None: print("[Saga] compensate: release inventory")
    OrderSaga().run()

def main() -> None:
    print("=== Saga Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
