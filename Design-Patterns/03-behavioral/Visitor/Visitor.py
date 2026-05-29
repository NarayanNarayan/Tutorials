"""
Visitor Pattern (behavioral)
Theme: Notifications and orders
Apply multiple operations to order event nodes.
"""
from __future__ import annotations
class EventVisitor:
    def visit_created(self, e: "CreatedEvent") -> None: raise NotImplementedError
    def visit_shipped(self, e: "ShippedEvent") -> None: raise NotImplementedError
class EventNode:
    def accept(self, v: EventVisitor) -> None: raise NotImplementedError
class CreatedEvent(EventNode):
    def __init__(self, event_id: str) -> None: self.event_id = event_id
    def accept(self, v: EventVisitor) -> None: v.visit_created(self)
class ShippedEvent(EventNode):
    def __init__(self, event_id: str) -> None: self.event_id = event_id
    def accept(self, v: EventVisitor) -> None: v.visit_shipped(self)
class LogVisitor(EventVisitor):
    def visit_created(self, e: CreatedEvent) -> None: print(f"[log] created {e.event_id}")
    def visit_shipped(self, e: ShippedEvent) -> None: print(f"[log] shipped {e.event_id}")
def main() -> None:
    print("=== Visitor Demo ===")
    nodes: list[EventNode] = [CreatedEvent("A-300"), ShippedEvent("A-300")]
    log = LogVisitor()
    for node in nodes: node.accept(log)
    print("=== Done ===")
if __name__ == "__main__": main()
