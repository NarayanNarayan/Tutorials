"""
FluxRedux Pattern (08-frontend)
Theme: UI state and data flow
Unidirectional data flow: actions → reducer → new state → view.
"""
from __future__ import annotations

def _run() -> None:
    class Store:
        def __init__(self) -> None: self.state = {"count": 0}
        def reduce(self, action: str) -> None:
            if action == "INC": self.state["count"] += 1
            print(f"[Store] {action} -> count={self.state['count']}")
        def dispatch(self, action: str) -> None: self.reduce(action)
    s = Store(); s.dispatch("INC"); s.dispatch("INC")

def main() -> None:
    print("=== FluxRedux Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
