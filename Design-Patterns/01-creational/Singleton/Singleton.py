"""
Singleton Pattern (creational)
Theme: AppConfig / Document creation
Ensure a single AppConfig instance with global access.
"""

from __future__ import annotations

from threading import Lock
from typing import ClassVar


class AppConfig:
    _instance: ClassVar[AppConfig | None] = None
    _lock: ClassVar[Lock] = Lock()

    def __init__(self) -> None:
        self.environment = "production"
        self.settings = {"theme": "light", "locale": "en-US"}
        print("[Singleton] AppConfig constructed")

    @classmethod
    def get_instance(cls) -> AppConfig:
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    cls._instance = cls()
        return cls._instance


def main() -> None:
    print("=== Singleton Demo ===")
    first = AppConfig.get_instance()
    second = AppConfig.get_instance()
    print(f"Same instance: {first is second}")
    first.settings["theme"] = "dark"
    print(f"Environment: {second.environment}")
    print(f"Theme from second ref: {second.settings['theme']}")
    print("=== Done ===")


if __name__ == "__main__":
    main()
