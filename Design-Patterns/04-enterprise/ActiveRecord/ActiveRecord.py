"""
ActiveRecord Pattern (04-enterprise)
Theme: Orders, users, and persistence
An object that wraps a database row and carries both data and access methods.
"""
from __future__ import annotations

def _run() -> None:
    class User:
        _table: dict[int, dict] = {1: {"name": "Ada"}}
        def __init__(self, i: int = 0, n: str = "") -> None: self.id, self.name = i, n
        def save(self) -> None:
            User._table[self.id] = {"name": self.name}
            print(f"[ActiveRecord] save id={self.id}")
        @classmethod
        def find(cls, i: int) -> "User | None":
            row = cls._table.get(i)
            if not row: return None
            u = cls(i, row["name"])
            print(f"[ActiveRecord] find({i}) -> {u.name}")
            return u
    u = User(2, "Lin"); u.save()
    found = User.find(2)

def main() -> None:
    print("=== ActiveRecord Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
