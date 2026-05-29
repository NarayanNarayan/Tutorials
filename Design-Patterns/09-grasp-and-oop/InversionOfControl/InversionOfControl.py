"""
InversionOfControl Pattern (09-grasp-and-oop)
Theme: Responsibility and composition
Framework controls flow and calls application code via hooks/callbacks.
"""
from __future__ import annotations

def _run() -> None:
    class Framework:
        def __init__(self) -> None: self.plugins: list = []
        def register(self, plugin) -> None: self.plugins.append(plugin)
        def run(self) -> None:
            print("[IoC] framework starting")
            for p in self.plugins: p.on_start()
    class AuditPlugin:
        def on_start(self) -> None: print("[Plugin] audit hook")
    fw = Framework(); fw.register(AuditPlugin()); fw.run()

def main() -> None:
    print("=== InversionOfControl Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
