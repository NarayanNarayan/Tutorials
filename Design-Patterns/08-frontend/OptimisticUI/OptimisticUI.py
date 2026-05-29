"""
OptimisticUI Pattern (08-frontend)
Theme: UI state and data flow
Update UI immediately assuming success; rollback on failure.
"""
from __future__ import annotations

def _run() -> None:
    ui = {"likes": 10}
    def optimistic_like() -> None:
        prev = ui["likes"]; ui["likes"] += 1
        print(f"[UI] optimistic likes={ui['likes']}")
        ok = False
        if not ok:
            ui["likes"] = prev; print(f"[UI] rollback likes={ui['likes']}")
    optimistic_like()

def main() -> None:
    print("=== OptimisticUI Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
