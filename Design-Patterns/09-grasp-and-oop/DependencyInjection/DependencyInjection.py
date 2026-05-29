"""
DependencyInjection Pattern (09-grasp-and-oop)
Theme: Responsibility and composition
Supply dependencies from outside rather than creating them inside a class.
"""
from __future__ import annotations

def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class OrderService:
        def __init__(self, logger: Logger) -> None: self.logger = logger
        def place(self, oid: int) -> None: self.logger.info(f"placed order {oid}")
    svc = OrderService(Logger()); svc.place(42)

def main() -> None:
    print("=== DependencyInjection Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
