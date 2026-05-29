"""
ContainerPresentational Pattern (08-frontend)
Theme: UI state and data flow
Split components into smart (data/logic) and dumb (render-only) parts.
"""
from __future__ import annotations

def _run() -> None:
    class UserList:
        def __init__(self, props: dict) -> None: self.props = props
        def render(self) -> None: print(f"[Presentational] users={self.props['users']}")
    class UserListContainer:
        def load(self) -> UserList:
            users = ["Ada", "Lin"]; print("[Container] fetched users")
            return UserList({"users": users})
    UserListContainer().load().render()

def main() -> None:
    print("=== ContainerPresentational Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
