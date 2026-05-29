"""
Python Idiom: Descriptors
Managed attribute access via __get__ and __set__.
"""
from __future__ import annotations


class ValidatedString:
    def __set_name__(self, owner: type, name: str) -> None:
        self.public_name = name
        self.private_name = f"_{name}"

    def __get__(self, obj: object | None, objtype: type | None = None) -> str:
        if obj is None:
            return self  # type: ignore[return-value]
        return getattr(obj, self.private_name, "")

    def __set__(self, obj: object, value: str) -> None:
        if not isinstance(value, str) or not value.strip():
            raise ValueError("value must be a non-empty string")
        setattr(obj, self.private_name, value)


class User:
    name = ValidatedString()

    def __init__(self, name: str) -> None:
        self.name = name


def main() -> None:
    print("=== Descriptors Demo ===")
    user = User("Ada")
    print("name:", user.name)
    try:
        user.name = "   "
    except ValueError as err:
        print("validation:", err)
    print("=== Done ===")


if __name__ == "__main__":
    main()
