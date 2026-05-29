"""
AbstractFactory Pattern (creational)
Theme: AppConfig / Document creation
Create families of related UI widgets for a Document editor theme.
"""

from __future__ import annotations

from abc import ABC, abstractmethod


class Button(ABC):
    @abstractmethod
    def render(self) -> None: ...


class Toolbar(ABC):
    @abstractmethod
    def show(self) -> None: ...


class LightButton(Button):
    def render(self) -> None:
        print("[LightButton] Primary action")


class DarkButton(Button):
    def render(self) -> None:
        print("[DarkButton] Primary action")


class LightToolbar(Toolbar):
    def show(self) -> None:
        print("[LightToolbar] Save | Export")


class DarkToolbar(Toolbar):
    def show(self) -> None:
        print("[DarkToolbar] Save | Export")


class UIFactory(ABC):
    @abstractmethod
    def create_button(self) -> Button: ...

    @abstractmethod
    def create_toolbar(self) -> Toolbar: ...


class LightThemeFactory(UIFactory):
    def create_button(self) -> Button:
        return LightButton()

    def create_toolbar(self) -> Toolbar:
        return LightToolbar()


class DarkThemeFactory(UIFactory):
    def create_button(self) -> Button:
        return DarkButton()

    def create_toolbar(self) -> Toolbar:
        return DarkToolbar()


class DocumentEditor:
    def __init__(self, factory: UIFactory) -> None:
        self._button = factory.create_button()
        self._toolbar = factory.create_toolbar()

    def paint(self) -> None:
        print("--- Document Editor ---")
        self._toolbar.show()
        self._button.render()


def main() -> None:
    print("=== Abstract Factory Demo ===")
    DocumentEditor(LightThemeFactory()).paint()
    DocumentEditor(DarkThemeFactory()).paint()
    print("=== Done ===")


if __name__ == "__main__":
    main()
