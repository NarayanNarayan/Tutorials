"""
RetryWithBackoff Pattern (07-integration)
Theme: Legacy and distributed integration
Retry failed operations with increasing delays to avoid overwhelming systems.
"""
from __future__ import annotations

def _run() -> None:
    import time
    class Retry:
        def __init__(self, max_attempts: int = 4) -> None:
            self.max_attempts = max_attempts; self.attempt = 0
        def run(self, fn) -> None:
            delay = 0.1
            while self.attempt < self.max_attempts:
                self.attempt += 1
                try:
                    fn(); print(f"[Retry] success on attempt {self.attempt}"); return
                except Exception as e:
                    print(f"[Retry] attempt {self.attempt} failed: {e}, wait {delay:.1f}s")
                    time.sleep(delay); delay *= 2
    calls = {"n": 0}
    def flaky():
        calls["n"] += 1
        if calls["n"] < 3: raise RuntimeError("timeout")
    Retry().run(flaky)

def main() -> None:
    print("=== RetryWithBackoff Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
