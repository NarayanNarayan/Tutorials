"""
ProducerConsumer Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Decouple data production from consumption via a shared buffer.
"""
from __future__ import annotations

def _run() -> None:
    import queue, threading
    q: queue.Queue[str] = queue.Queue(maxsize=2)
    def producer() -> None:
        for i in range(3):
            q.put(f"task-{i}"); print(f"[Producer] enqueued task-{i}")
    def consumer() -> None:
        for _ in range(3):
            item = q.get(); print(f"[Consumer] processed {item}"); q.task_done()
    t1, t2 = threading.Thread(target=producer), threading.Thread(target=consumer)
    t1.start(); t2.start(); t1.join(); t2.join()

def main() -> None:
    print("=== ProducerConsumer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
