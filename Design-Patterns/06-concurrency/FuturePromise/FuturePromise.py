"""
FuturePromise Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Represent a result that will be available asynchronously.
"""
from __future__ import annotations

def _run() -> None:
    import threading
    result: list[str] = []
    def async_work() -> None:
        result.append("data"); print("[Async] computed")
    t = threading.Thread(target=async_work); t.start()
    def then(cb) -> None:
        t.join(); cb(result[0] if result else "none")
    then(lambda v: print(f"[Promise] resolved: {v}"))

def main() -> None:
    print("=== FuturePromise Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
