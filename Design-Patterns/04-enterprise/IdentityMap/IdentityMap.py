"""
IdentityMap Pattern (04-enterprise)
Theme: Orders, users, and persistence
Ensure each object loads only once per session by keeping a map of IDs to instances.
"""
from __future__ import annotations

def _run() -> None:
    class IdentityMap:
        def __init__(self) -> None: self._cache: dict[int, object] = {}
        def get(self, cls: type, i: int, loader) -> object:
            key = (cls, i)
            if key not in self._cache:
                self._cache[key] = loader(i)
                print(f"[IdentityMap] loaded {cls.__name__}({i})")
            else:
                print(f"[IdentityMap] cache hit {cls.__name__}({i})")
            return self._cache[key]
    class User:
        def __init__(self, i: int) -> None: self.id = i
    imap = IdentityMap()
    db = {1: User(1)}
    a = imap.get(User, 1, lambda i: db[i])
    b = imap.get(User, 1, lambda i: db[i])
    print(f"Same instance: {a is b}")

def main() -> None:
    print("=== IdentityMap Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
