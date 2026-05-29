"""
Decorator Pattern (structural)
Theme: UI widgets and shapes
Decorate widgets with border and shadow behavior.
"""
from __future__ import annotations
class Widget:
    def draw(self) -> str: raise NotImplementedError
class TextView(Widget):
    def draw(self) -> str: return "TextView"
class BorderDecorator(Widget):
    def __init__(self, inner: Widget) -> None: self.inner = inner
    def draw(self) -> str: return f"{self.inner.draw()} + Border"
class ShadowDecorator(Widget):
    def __init__(self, inner: Widget) -> None: self.inner = inner
    def draw(self) -> str: return f"{self.inner.draw()} + Shadow"
def main() -> None:
    print("=== Decorator Demo ===")
    card: Widget = ShadowDecorator(BorderDecorator(TextView()))
    print(card.draw()); print("=== Done ===")
if __name__ == "__main__": main()
