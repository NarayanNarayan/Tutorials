"""
ReadWriteLock Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Allow multiple concurrent readers or one exclusive writer.
"""
from __future__ import annotations

def _run() -> None:
    import threading
    data, lock = {"value": 0}, threading.RLock()
    def read(i: int) -> None:
        with lock: print(f"[Reader-{i}] value={data['value']}")
    def write(v: int) -> None:
        with lock: data["value"] = v; print(f"[Writer] set value={v}")
    for i in range(2): threading.Thread(target=read, args=(i,)).start()
    threading.Thread(target=write, args=(42,)).start()
    import time; time.sleep(0.05)

def main() -> None:
    print("=== ReadWriteLock Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
