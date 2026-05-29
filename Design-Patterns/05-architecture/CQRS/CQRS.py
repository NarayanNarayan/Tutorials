"""
CQRS Pattern (05-architecture)
Theme: System structure and boundaries
Separate read models (queries) from write models (commands).
"""
from __future__ import annotations

def _run() -> None:
    class CommandBus:
        def dispatch(self, cmd: str, data: dict) -> None:
            print(f"[CommandBus] {cmd} {data}")
    class QueryBus:
        def ask(self, q: str, key: str):
            print(f"[QueryBus] {q} key={key}"); return {"name": "Ada"}
    cmd, qry = CommandBus(), QueryBus()
    cmd.dispatch("CreateUser", {"id": 1, "name": "Ada"})
    print(f"Result: {qry.ask('GetUser', '1')}")

def main() -> None:
    print("=== CQRS Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
