"""
DataMapper Pattern (04-enterprise)
Theme: Orders, users, and persistence
Move data between domain objects and database while keeping them independent.
"""
from __future__ import annotations

def _run() -> None:
    class User:
        def __init__(self, i: int, n: str) -> None: self.id, self.name = i, n
    class UserMapper:
        _db: dict[int, tuple[str, str]] = {1: ("Ada", "Lovelace")}
        @classmethod
        def to_domain(cls, uid: int) -> User | None:
            row = cls._db.get(uid)
            if not row: return None
            u = User(uid, f"{row[0]} {row[1]}")
            print(f"[Mapper] to_domain({uid}) -> {u.name}")
            return u
        @classmethod
        def insert(cls, u: User) -> None:
            parts = u.name.split(" ", 1)
            cls._db[u.id] = (parts[0], parts[1] if len(parts) > 1 else "")
            print(f"[Mapper] insert({u.id})")
    user = UserMapper.to_domain(1)
    if user: UserMapper.insert(user)

def main() -> None:
    print("=== DataMapper Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
