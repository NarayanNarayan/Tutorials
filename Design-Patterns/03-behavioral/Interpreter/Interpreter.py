"""
Interpreter Pattern (behavioral)
Theme: Notifications and orders
Interpret simple order-notification rule expressions.
"""
from __future__ import annotations
class Expr:
    def eval(self, tags: set[str]) -> bool: raise NotImplementedError
class Token(Expr):
    def __init__(self, token: str) -> None: self.token = token
    def eval(self, tags: set[str]) -> bool: return self.token in tags
class AndExpr(Expr):
    def __init__(self, left: Expr, right: Expr) -> None: self.left = left; self.right = right
    def eval(self, tags: set[str]) -> bool: return self.left.eval(tags) and self.right.eval(tags)
def main() -> None:
    print("=== Interpreter Demo ===")
    rule: Expr = AndExpr(Token("paid"), Token("vip"))
    tags = {"paid", "vip", "priority"}
    print(f"Rule matched: {rule.eval(tags)}")
    print("=== Done ===")
if __name__ == "__main__": main()
