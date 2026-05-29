"""
Bulkhead Pattern (05-architecture)
Theme: System structure and boundaries
Isolate resources so failure in one pool does not exhaust all resources.
"""
from __future__ import annotations

def _run() -> None:
    class Pool:
        def __init__(self, name: str, limit: int) -> None:
            self.name, self.limit, self.in_use = name, limit, 0
        def acquire(self) -> bool:
            if self.in_use >= self.limit:
                print(f"[Bulkhead] {self.name} pool full"); return False
            self.in_use += 1; print(f"[Bulkhead] {self.name} acquired ({self.in_use}/{self.limit})"); return True
        def release(self) -> None: self.in_use -= 1
    critical, bulk = Pool("critical", 2), Pool("bulk", 1)
    critical.acquire(); critical.acquire(); critical.acquire()
    bulk.acquire(); bulk.release(); critical.release()

def main() -> None:
    print("=== Bulkhead Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
