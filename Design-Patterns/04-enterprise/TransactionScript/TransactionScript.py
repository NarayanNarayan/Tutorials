"""
TransactionScript Pattern (04-enterprise)
Theme: Orders, users, and persistence
Organize business logic as procedural scripts, one procedure per use case.
"""
from __future__ import annotations

def _run() -> None:
    class ProcessOrderScript:
        @staticmethod
        def run(order_id: int, amount: float) -> None:
            print(f"[TransactionScript] validate order {order_id}")
            print(f"[TransactionScript] charge ${amount:.2f}")
            print(f"[TransactionScript] send confirmation for {order_id}")
    ProcessOrderScript.run(99, 120.50)

def main() -> None:
    print("=== TransactionScript Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
