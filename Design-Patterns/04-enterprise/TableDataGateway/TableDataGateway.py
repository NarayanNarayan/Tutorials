"""
TableDataGateway Pattern (04-enterprise)
Theme: Orders, users, and persistence
An object that acts as a Gateway to a database table, holding CRUD SQL.
"""
from __future__ import annotations

def _run() -> None:
    class UsersGateway:
        _rows: dict[int, str] = {}
        @classmethod
        def insert(cls, i: int, name: str) -> None:
            cls._rows[i] = name; print(f"[Gateway] INSERT users id={i}")
        @classmethod
        def select(cls, i: int) -> str | None:
            v = cls._rows.get(i); print(f"[Gateway] SELECT users id={i} -> {v}"); return v
        @classmethod
        def delete(cls, i: int) -> None:
            cls._rows.pop(i, None); print(f"[Gateway] DELETE users id={i}")
    UsersGateway.insert(1, "Ada"); UsersGateway.select(1); UsersGateway.delete(1)

def main() -> None:
    print("=== TableDataGateway Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
