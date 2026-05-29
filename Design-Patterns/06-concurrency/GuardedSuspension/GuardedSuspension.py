"""
GuardedSuspension Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Suspend execution until a condition becomes true, then proceed.
"""
from __future__ import annotations

def _run() -> None:
    import threading
    buffer: list[int] = []
    lock = threading.Condition()
    def consumer() -> None:
        with lock:
            while not buffer: print("[Consumer] waiting..."); lock.wait()
            v = buffer.pop(0); print(f"[Consumer] got {v}")
    def producer() -> None:
        import time; time.sleep(0.02)
        with lock:
            buffer.append(99); print("[Producer] produced 99"); lock.notify()
    threading.Thread(target=consumer).start(); threading.Thread(target=producer).start()
    import time; time.sleep(0.1)

def main() -> None:
    print("=== GuardedSuspension Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
