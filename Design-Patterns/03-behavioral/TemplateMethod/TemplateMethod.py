"""
TemplateMethod Pattern (behavioral)
Theme: Notifications and orders
Define fixed notification flow with customizable steps.
"""
from __future__ import annotations
class NotificationPipeline:
    def send(self, user: str, text: str) -> None:
        self.prepare(user); self.deliver(text); self.audit(user)
    def prepare(self, user: str) -> None: print(f"Prepare payload for {user}")
    def deliver(self, text: str) -> None: raise NotImplementedError
    def audit(self, user: str) -> None: print(f"Audit log for {user}")
class EmailPipeline(NotificationPipeline):
    def deliver(self, text: str) -> None: print(f"Email => {text}")
class SmsPipeline(NotificationPipeline):
    def deliver(self, text: str) -> None: print(f"SMS => {text}")
def main() -> None:
    print("=== Template Method Demo ===")
    EmailPipeline().send("alice", "Order delivered")
    SmsPipeline().send("bob", "Order delayed")
    print("=== Done ===")
if __name__ == "__main__": main()
