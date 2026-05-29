"""
Adapter Pattern (structural)
Theme: UI widgets and shapes
Convert a legacy shape API into a widget renderer interface.
"""
from __future__ import annotations
from dataclasses import dataclass
class LegacyCircle:
    def draw_circle(self, x: int, y: int, r: int) -> None:
        print(f"LegacyCircle({x},{y},{r})")
@dataclass
class CircleAdapter:
    legacy: LegacyCircle
    x: int; y: int; r: int
    def draw(self) -> None:
        self.legacy.draw_circle(self.x, self.y, self.r)
def main() -> None:
    print("=== Adapter Demo ===")
    card_avatar = CircleAdapter(LegacyCircle(), 20, 12, 8)
    card_avatar.draw()
    print("=== Done ===")
if __name__ == "__main__":
    main()
