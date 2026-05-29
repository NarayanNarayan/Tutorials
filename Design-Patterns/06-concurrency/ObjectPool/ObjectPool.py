"""
ObjectPool Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Reuse expensive objects instead of creating and destroying them repeatedly.
"""
from __future__ import annotations

def _run() -> None:
    class Connection:
        _id = 0
        def __init__(self) -> None:
            Connection._id += 1; self.id = Connection._id
            print(f"[Pool] created connection {self.id}")
        def close(self) -> None: print(f"[Pool] closed connection {self.id}")
    class ObjectPool:
        def __init__(self, size: int) -> None:
            self._free = [Connection() for _ in range(size)]
        def acquire(self) -> Connection:
            c = self._free.pop(); print(f"[Pool] acquire conn {c.id}"); return c
        def release(self, c: Connection) -> None:
            self._free.append(c); print(f"[Pool] release conn {c.id}")
    pool = ObjectPool(2); c1 = pool.acquire(); pool.release(c1); c2 = pool.acquire()

def main() -> None:
    print("=== ObjectPool Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
