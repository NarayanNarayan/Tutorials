"""
SecureProxy Pattern (10-security)
Theme: Auth, claims, and secrets
Control access to sensitive operations through an authorization-checking proxy.
"""
from __future__ import annotations

def _run() -> None:
    class Document:
        def read(self) -> str: return "secret-content"
    class SecureProxy:
        def __init__(self, doc: Document, token: str) -> None:
            self.doc, self.token = doc, token
        def read(self) -> str:
            if self.token != "valid":
                print("[SecureProxy] denied"); return ""
            print("[SecureProxy] authorized"); return self.doc.read()
    print(SecureProxy(Document(), "bad").read())
    print(SecureProxy(Document(), "valid").read())

def main() -> None:
    print("=== SecureProxy Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
