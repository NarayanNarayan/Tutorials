"""
FactoryMethod Pattern (creational)
Theme: AppConfig / Document creation
Subclasses decide which Document product to create.
"""

from __future__ import annotations

from abc import ABC, abstractmethod


class Document(ABC):
    @abstractmethod
    def open(self) -> None: ...

    @abstractmethod
    def type(self) -> str: ...


class HtmlDocument(Document):
    def open(self) -> None:
        print("[HtmlDocument] Rendering HTML report")

    def type(self) -> str:
        return "HTML"


class PdfDocument(Document):
    def open(self) -> None:
        print("[PdfDocument] Rendering PDF report")

    def type(self) -> str:
        return "PDF"


class DocumentCreator(ABC):
    @abstractmethod
    def create_document(self) -> Document: ...

    def deliver(self) -> None:
        doc = self.create_document()
        print(f"Delivering {doc.type()} document")
        doc.open()


class WebCreator(DocumentCreator):
    def create_document(self) -> Document:
        return HtmlDocument()


class PrintCreator(DocumentCreator):
    def create_document(self) -> Document:
        return PdfDocument()


def main() -> None:
    print("=== Factory Method Demo ===")
    WebCreator().deliver()
    PrintCreator().deliver()
    print("=== Done ===")


if __name__ == "__main__":
    main()
