"""
AntiCorruptionLayer Pattern (07-integration)
Theme: Legacy and distributed integration
Translate between legacy/external models and your domain model.
"""
from __future__ import annotations

def _run() -> None:
    class LegacyOrderDTO:
        def __init__(self) -> None: self.cust_nm, self.amt_cents = "ADA", 5000
    class Order:
        def __init__(self, customer: str, total: float) -> None:
            self.customer, self.total = customer, total
    class OrderAcl:
        @staticmethod
        def to_domain(dto: LegacyOrderDTO) -> Order:
            o = Order(dto.cust_nm.title(), dto.amt_cents / 100)
            print(f"[ACL] translated -> Order({o.customer}, ${o.total})"); return o
    OrderAcl.to_domain(LegacyOrderDTO())

def main() -> None:
    print("=== AntiCorruptionLayer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
