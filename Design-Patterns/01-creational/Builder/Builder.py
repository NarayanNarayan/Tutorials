"""
Builder Pattern (creational)
Theme: AppConfig / Document creation
Step-by-step construction of a complex Document.
"""

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass
class Document:
    title: str = "Untitled"
    author: str = "Anonymous"
    include_toc: bool = False
    include_index: bool = False

    def summary(self) -> None:
        print(
            f"Document{{title='{self.title}', author='{self.author}', "
            f"toc={self.include_toc}, index={self.include_index}}}"
        )


class DocumentBuilder:
    def __init__(self) -> None:
        self._doc = Document()

    def title(self, value: str) -> DocumentBuilder:
        self._doc.title = value
        return self

    def author(self, value: str) -> DocumentBuilder:
        self._doc.author = value
        return self

    def with_toc(self) -> DocumentBuilder:
        self._doc.include_toc = True
        return self

    def with_index(self) -> DocumentBuilder:
        self._doc.include_index = True
        return self

    def build(self) -> Document:
        return self._doc


def main() -> None:
    print("=== Builder Demo ===")
    DocumentBuilder().title("Design Patterns Guide").author("GoF Team").with_toc().with_index().build().summary()
    DocumentBuilder().title("Draft Notes").build().summary()
    print("=== Done ===")


if __name__ == "__main__":
    main()
