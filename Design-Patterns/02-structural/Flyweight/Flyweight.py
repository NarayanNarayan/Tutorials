"""
Flyweight Pattern (structural)
Theme: UI widgets and shapes
Share immutable icon style data across many widget instances.
"""
from __future__ import annotations
from dataclasses import dataclass
@dataclass(frozen=True)
class IconStyle: glyph: str; color: str
class IconFactory:
    def __init__(self) -> None: self._cache: dict[str, IconStyle] = {}
    def get(self, glyph: str, color: str) -> IconStyle:
        key = f"{glyph}:{color}"
        if key not in self._cache: self._cache[key] = IconStyle(glyph, color)
        return self._cache[key]
def main() -> None:
    print("=== Flyweight Demo ===")
    f = IconFactory()
    for i in range(5):
        s = f.get("bell", "blue")
        print(f"Notification {i} uses {s.glyph}/{s.color}")
    print(f"Cached styles: {len(f._cache)}")
    print("=== Done ===")
if __name__ == "__main__": main()
