"""
Strategy Pattern (behavioral)
Theme: Notifications and orders
Switch order-discount calculation algorithms at runtime.
"""
from __future__ import annotations
class DiscountStrategy:
    def apply(self, total: float) -> float: raise NotImplementedError
class NoDiscount(DiscountStrategy):
    def apply(self, total: float) -> float: return total
class VipDiscount(DiscountStrategy):
    def apply(self, total: float) -> float: return total * 0.9
class OrderCalculator:
    def __init__(self, strategy: DiscountStrategy) -> None: self.strategy = strategy
    def set(self, strategy: DiscountStrategy) -> None: self.strategy = strategy
    def checkout(self, total: float) -> float: return self.strategy.apply(total)
def main() -> None:
    print("=== Strategy Demo ===")
    c = OrderCalculator(NoDiscount()); print("Regular:", c.checkout(200))
    c.set(VipDiscount()); print("VIP:", c.checkout(200))
    print("=== Done ===")
if __name__ == "__main__": main()
