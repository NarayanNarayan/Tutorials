"""
Memento Pattern (behavioral)
Theme: Notifications and orders
Store and restore order-note history safely.
"""
from dataclasses import dataclass
@dataclass(frozen=True)
class Snapshot:
    note: str
class OrderDraft:
    def __init__(self) -> None: self.note = ""
    def save(self) -> Snapshot: return Snapshot(self.note)
    def restore(self, snap: Snapshot) -> None: self.note = snap.note
def main() -> None:
    print("=== Memento Demo ===")
    draft = OrderDraft(); draft.note = "Packed"; v1 = draft.save(); draft.note = "Packed + gift wrap"
    print("Current:", draft.note); draft.restore(v1); print("Restored:", draft.note)
    print("=== Done ===")
if __name__ == "__main__": main()
