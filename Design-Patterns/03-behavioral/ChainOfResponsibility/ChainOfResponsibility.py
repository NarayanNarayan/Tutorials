"""
ChainOfResponsibility Pattern (behavioral)
Theme: Notifications and orders
Route order alerts across escalating notification handlers.
"""
from __future__ import annotations
class Handler:
    def __init__(self) -> None: self.next: Handler | None = None
    def set_next(self, h: Handler) -> Handler: self.next = h; return h
    def handle(self, priority: int, msg: str) -> None:
        if not self.process(priority, msg) and self.next: self.next.handle(priority, msg)
    def process(self, priority: int, msg: str) -> bool: return False
class EmailHandler(Handler):
    def process(self, priority: int, msg: str) -> bool:
        if priority <= 1: print(f"Email: {msg}"); return True
        return False
class SmsHandler(Handler):
    def process(self, priority: int, msg: str) -> bool:
        if priority == 2: print(f"SMS: {msg}"); return True
        return False
class PagerHandler(Handler):
    def process(self, priority: int, msg: str) -> bool: print(f"Pager: {msg}"); return True
def main() -> None:
    print("=== Chain Demo ===")
    root = EmailHandler(); root.set_next(SmsHandler()).set_next(PagerHandler())
    root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage")
    print("=== Done ===")
if __name__ == "__main__": main()
