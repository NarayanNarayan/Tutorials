"""
Specification Pattern (09-grasp-and-oop)
Theme: Responsibility and composition
Encapsulate business rules as composable predicate objects.
"""
from __future__ import annotations

def _run() -> None:
    class Spec:
        def is_satisfied_by(self, candidate: dict) -> bool: raise NotImplementedError
        def __and__(self, other: "Spec") -> "Spec": return AndSpec(self, other)
    class AndSpec(Spec):
        def __init__(self, a: Spec, b: Spec) -> None: self.a, self.b = a, b
        def is_satisfied_by(self, c: dict) -> bool: return self.a.is_satisfied_by(c) and self.b.is_satisfied_by(c)
    class AgeOver(Spec):
        def __init__(self, n: int) -> None: self.n = n
        def is_satisfied_by(self, c: dict) -> bool: return c["age"] >= self.n
    class ActiveSpec(Spec):
        def is_satisfied_by(self, c: dict) -> bool: return c.get("active", False)
    rule = AgeOver(18) & ActiveSpec()
    print(f"[Spec] Ada eligible={rule.is_satisfied_by({'name':'Ada','age':30,'active':True})}")

def main() -> None:
    print("=== Specification Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
