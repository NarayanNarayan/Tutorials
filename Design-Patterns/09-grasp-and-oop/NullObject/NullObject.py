"""
NullObject Pattern (09-grasp-and-oop)
Theme: Responsibility and composition
Use a no-op object instead of null checks.
"""
from __future__ import annotations

def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class NullLogger(Logger):
        def info(self, msg: str) -> None: pass
    def greet(logger: Logger, name: str) -> None:
        logger.info(f"hello {name}")
        print(f"[App] greeted {name}")
    greet(NullLogger(), "Ada"); greet(Logger(), "Lin")

def main() -> None:
    print("=== NullObject Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
