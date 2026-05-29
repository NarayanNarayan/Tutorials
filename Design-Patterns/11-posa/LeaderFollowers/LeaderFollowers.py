"""
LeaderFollowers Pattern (11-posa)
Theme: Event loops and async dispatch
Leader thread accepts work; follower threads process it to reduce contention.
"""
from __future__ import annotations

def _run() -> None:
    class LeaderFollowers:
        def __init__(self) -> None: self.queue: list[str] = []
        def accept(self, req: str) -> None:
            print(f"[Leader] accepted {req}"); self.queue.append(req)
        def process(self) -> None:
            while self.queue:
                item = self.queue.pop(0)
                print(f"[Follower] processing {item}")
    pool = LeaderFollowers()
    pool.accept("conn-1"); pool.process()

def main() -> None:
    print("=== LeaderFollowers Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
