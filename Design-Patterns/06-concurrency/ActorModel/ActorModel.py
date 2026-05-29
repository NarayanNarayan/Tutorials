"""
ActorModel Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Encapsulate state behind actors that communicate only via asynchronous messages.
"""
from __future__ import annotations

def _run() -> None:
    import queue
    class Actor:
        def __init__(self, name: str) -> None:
            self.name, self.mailbox = name, queue.Queue()
        def send(self, msg: str) -> None: self.mailbox.put(msg)
        def run_once(self) -> None:
            msg = self.mailbox.get(); print(f"[{self.name}] received {msg}")
    a = Actor("Counter"); a.send("increment"); a.send("get"); a.run_once(); a.run_once()

def main() -> None:
    print("=== ActorModel Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
