"""
Bridge Pattern (structural)
Theme: UI widgets and shapes
Separate shape abstraction from renderer implementation.
"""
from __future__ import annotations
from dataclasses import dataclass
class Renderer:
    def render_circle(self, radius: float) -> None: raise NotImplementedError
class SvgRenderer(Renderer):
    def render_circle(self, radius: float) -> None: print(f"SVG circle r={radius}")
class CanvasRenderer(Renderer):
    def render_circle(self, radius: float) -> None: print(f"Canvas circle r={radius}")
@dataclass
class Circle:
    renderer: Renderer; radius: float
    def draw(self) -> None: self.renderer.render_circle(self.radius)
def main() -> None:
    print("=== Bridge Demo ===")
    Circle(SvgRenderer(), 10).draw(); Circle(CanvasRenderer(), 10).draw()
    print("=== Done ===")
if __name__ == "__main__": main()
