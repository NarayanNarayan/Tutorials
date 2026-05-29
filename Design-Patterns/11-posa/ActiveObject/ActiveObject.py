"""
ActiveObject Pattern (11-posa)
Theme: Event loops and async dispatch
Method calls execute asynchronously on a dedicated thread via request queue.
"""
from __future__ import annotations

def _run() -> None:
    import queue, threading
    class ActiveObject:
        def __init__(self) -> None:
            self.q: queue.Queue = queue.Queue()
            self.worker = threading.Thread(target=self._loop, daemon=True)
            self.worker.start()
        def _loop(self) -> None:
            fn = self.q.get(); fn(); self.q.task_done()
        def invoke(self, fn) -> None:
            print("[ActiveObject] enqueue method"); self.q.put(fn)
    ao = ActiveObject()
    ao.invoke(lambda: print("[ActiveObject] method runs on worker"))
    ao.q.join()

def main() -> None:
    print("=== ActiveObject Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
