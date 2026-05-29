"""
Proxy Pattern (structural)
Theme: UI widgets and shapes
Control access to expensive image loading in widgets.
"""
from __future__ import annotations
class RealImage:
    def __init__(self, path: str) -> None:
        self.path = path
        print(f"Loading {path}")
    def draw(self) -> None: print(f"Drawing {self.path}")
class ImageProxy:
    def __init__(self, path: str) -> None:
        self.path = path
        self.real: RealImage | None = None
    def draw(self) -> None:
        if self.real is None: self.real = RealImage(self.path)
        self.real.draw()
def main() -> None:
    print("=== Proxy Demo ===")
    thumb = ImageProxy("hero-banner.png")
    print("Image proxy created")
    thumb.draw(); thumb.draw()
    print("=== Done ===")
if __name__ == "__main__": main()
