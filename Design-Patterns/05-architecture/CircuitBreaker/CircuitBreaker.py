"""
CircuitBreaker Pattern (05-architecture)
Theme: System structure and boundaries
Prevent cascading failures by stopping calls to failing dependencies.
"""
from __future__ import annotations

def _run() -> None:
    class CircuitBreaker:
        def __init__(self, threshold: int = 2) -> None:
            self.failures, self.threshold, self.state = 0, threshold, "CLOSED"
        def call(self, fn) -> str:
            if self.state == "OPEN":
                print("[CircuitBreaker] OPEN — fast fail"); return "fallback"
            try:
                result = fn(); self.failures = 0; print(f"[CircuitBreaker] {self.state} success"); return result
            except Exception:
                self.failures += 1
                if self.failures >= self.threshold:
                    self.state = "OPEN"; print("[CircuitBreaker] tripped to OPEN")
                raise
    cb = CircuitBreaker(2)
    for _ in range(3):
        try: cb.call(lambda: (_ for _ in ()).throw(RuntimeError("down")))
        except RuntimeError: pass
    cb.call(lambda: "ok")

def main() -> None:
    print("=== CircuitBreaker Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
