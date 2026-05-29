"""
EventSourcing Pattern (05-architecture)
Theme: System structure and boundaries
Persist state as a sequence of events rather than current snapshot only.
"""
from __future__ import annotations

def _run() -> None:
    class Account:
        def __init__(self) -> None: self.balance = 0.0
        def apply(self, events: list[tuple]) -> None:
            for kind, amt in events:
                if kind == "Deposited": self.balance += amt
                elif kind == "Withdrawn": self.balance -= amt
            print(f"[EventSourcing] rebuilt balance=${self.balance:.2f}")
    log: list[tuple] = []
    log.append(("Deposited", 100)); log.append(("Withdrawn", 30))
    for e in log: print(f"[Store] append {e[0]} ${e[1]}")
    Account().apply(log)

def main() -> None:
    print("=== EventSourcing Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
