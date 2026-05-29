"""
UnitOfWork Pattern (04-enterprise)
Theme: Orders, users, and persistence
Track changes to objects during a business transaction and commit atomically.
"""
from __future__ import annotations

def _run() -> None:
    class User:
        def __init__(self, i: int, n: str) -> None: self.id, self.name = i, n
    class UnitOfWork:
        def __init__(self) -> None: self.new, self.dirty = [], []
        def register_new(self, u: User) -> None:
            self.new.append(u); print(f"[UoW] new {u.id}")
        def register_dirty(self, u: User) -> None:
            self.dirty.append(u); print(f"[UoW] dirty {u.id}")
        def commit(self) -> None:
            print(f"[UoW] commit {len(self.new)} new, {len(self.dirty)} dirty")
            self.new.clear(); self.dirty.clear()
    uow = UnitOfWork(); u = User(1, "Ada")
    uow.register_new(u); u.name = "Augusta"; uow.register_dirty(u); uow.commit()

def main() -> None:
    print("=== UnitOfWork Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
