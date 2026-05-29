"""
Composite Pattern (structural)
Theme: UI widgets and shapes
Compose widgets into trees and render uniformly.
"""
from __future__ import annotations
from dataclasses import dataclass, field
class Widget:
    def render(self, depth: int) -> None: raise NotImplementedError
@dataclass
class Button(Widget):
    name: str
    def render(self, depth: int) -> None: print(f"{'  '*depth}- Button:{self.name}")
@dataclass
class Panel(Widget):
    name: str
    children: list[Widget] = field(default_factory=list)
    def add(self, w: Widget) -> None: self.children.append(w)
    def render(self, depth: int) -> None:
        print(f"{'  '*depth}+ Panel:{self.name}")
        for child in self.children: child.render(depth + 1)
def main() -> None:
    print("=== Composite Demo ===")
    root = Panel("Dashboard"); root.add(Button("Refresh")); toolbar = Panel("Toolbar"); toolbar.add(Button("Save")); toolbar.add(Button("Export")); root.add(toolbar); root.render(0)
    print("=== Done ===")
if __name__ == "__main__": main()
