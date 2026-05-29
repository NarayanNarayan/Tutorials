"""
Observer Pattern (behavioral)
Theme: Notifications and orders
Publish order events to multiple notification subscribers.
"""
from __future__ import annotations
class Subscriber:
    def update(self, event: str) -> None: raise NotImplementedError
class EmailSubscriber(Subscriber):
    def update(self, event: str) -> None: print(f"Email => {event}")
class SmsSubscriber(Subscriber):
    def update(self, event: str) -> None: print(f"SMS => {event}")
class OrderEvents:
    def __init__(self) -> None: self._subs: list[Subscriber] = []
    def subscribe(self, sub: Subscriber) -> None: self._subs.append(sub)
    def publish(self, event: str) -> None:
        for sub in self._subs: sub.update(event)
def main() -> None:
    print("=== Observer Demo ===")
    events = OrderEvents(); events.subscribe(EmailSubscriber()); events.subscribe(SmsSubscriber()); events.publish("Order A-200 shipped")
    print("=== Done ===")
if __name__ == "__main__": main()
