"""
Proactor Pattern (11-posa)
Theme: Event loops and async dispatch
Initiate async I/O and notify completion handlers when done.
"""
from __future__ import annotations

def _run() -> None:
    class Proactor:
        def __init__(self) -> None: self.completions: list = []
        def async_read(self, on_complete) -> None:
            print("[Proactor] async read started")
            data = "payload"; self.completions.append(lambda: on_complete(data))
        def run_completions(self) -> None:
            print("[Proactor] completion loop")
            while self.completions: self.completions.pop(0)()
    p = Proactor()
    p.async_read(lambda d: print(f"[Handler] read complete: {d}"))
    p.run_completions()

def main() -> None:
    print("=== Proactor Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
