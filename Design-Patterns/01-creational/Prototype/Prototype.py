"""
Prototype Pattern (creational)
Theme: AppConfig / Document creation
Clone Document templates instead of rebuilding from scratch.
"""

from __future__ import annotations

import copy
from dataclasses import dataclass, field


@dataclass
class Document:
    title: str
    sections: list[str] = field(default_factory=list)

    def copy(self) -> Document:
        return Document(self.title, self.sections.copy())

    def add_section(self, section: str) -> None:
        self.sections.append(section)

    def show(self) -> None:
        print(f"{self.title} -> {self.sections}")


class DocumentRegistry:
    def __init__(self) -> None:
        self._templates: dict[str, Document] = {}

    def register(self, key: str, doc: Document) -> None:
        self._templates[key] = doc

    def create(self, key: str) -> Document:
        return self._templates[key].copy()


def main() -> None:
    print("=== Prototype Demo ===")
    registry = DocumentRegistry()
    invoice = Document("Invoice", ["Header", "Line Items"])
    registry.register("invoice", invoice)
    cloned = registry.create("invoice")
    cloned.add_section("Totals")
    print("Template:")
    invoice.show()
    print("Clone:")
    cloned.show()
    print("=== Done ===")


if __name__ == "__main__":
    main()
