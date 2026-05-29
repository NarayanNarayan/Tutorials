"""
Python Idiom: Context Managers
RAII-style resource cleanup using `with` and __enter__/__exit__.
"""
from __future__ import annotations


class ManagedResource:
    def __init__(self, name: str) -> None:
        self.name = name

    def __enter__(self) -> "ManagedResource":
        print(f"[resource] opened {self.name}")
        return self

    def __exit__(self, exc_type, exc, tb) -> None:
        print(f"[resource] closed {self.name}")


def main() -> None:
    print("=== Context Managers Demo ===")
    with ManagedResource("database") as resource:
        print(f"Using {resource.name}")
    print("=== Done ===")


if __name__ == "__main__":
    main()
