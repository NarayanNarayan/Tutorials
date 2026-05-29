"""
ClaimsBasedIdentity Pattern (10-security)
Theme: Auth, claims, and secrets
Represent identity and permissions as a set of claims rather than roles only.
"""
from __future__ import annotations

def _run() -> None:
    class ClaimsIdentity:
        def __init__(self, claims: dict) -> None: self.claims = claims
        def has_role(self, role: str) -> bool: return self.claims.get("role") == role
    user = ClaimsIdentity({"sub": "user-1", "role": "admin", "scope": "orders:write"})
    print(f"[Claims] sub={user.claims['sub']} admin={user.has_role('admin')}")

def main() -> None:
    print("=== ClaimsBasedIdentity Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
