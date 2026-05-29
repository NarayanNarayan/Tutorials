"""
SecretsVault Pattern (10-security)
Theme: Auth, claims, and secrets
Centralize secret storage, access control, rotation, and audit.
"""
from __future__ import annotations

def _run() -> None:
    class Vault:
        def get(self, key: str) -> str: raise NotImplementedError
    class FileVault(Vault):
        def __init__(self) -> None: self._secrets = {"DB_PASSWORD": "local-dev-secret"}
        def get(self, key: str) -> str:
            v = self._secrets.get(key, ""); print(f"[Vault] read {key}"); return v
    class App:
        def __init__(self, vault: Vault) -> None: self.vault = vault
        def connect_db(self) -> None:
            pwd = self.vault.get("DB_PASSWORD"); print(f"[App] connect with pwd len={len(pwd)}")
    App(FileVault()).connect_db()

def main() -> None:
    print("=== SecretsVault Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
