"""
Repository Pattern (04-enterprise)
Theme: Orders, users, and persistence
Mediate between domain and data mapping layers using a collection-like interface.
"""
from __future__ import annotations
from dataclasses import dataclass

@dataclass
class User:
    id: int
    name: str

class UserRepository:
    def __init__(self) -> None:
        self._store: dict[int, User] = {}

    def save(self, user: User) -> None:
        self._store[user.id] = user
        print(f"[Repository] saved User({user.id}, {user.name})")

    def find(self, user_id: int) -> User | None:
        user = self._store.get(user_id)
        print(f"[Repository] find({user_id}) -> {user}")
        return user

def main() -> None:
    print("=== Repository Demo ===")
    repo = UserRepository()
    repo.save(User(1, "Ada"))
    repo.save(User(2, "Lin"))
    found = repo.find(1)
    print(f"Loaded: {found.name if found else 'none'}")
    print("=== Done ===")

if __name__ == "__main__":
    main()
