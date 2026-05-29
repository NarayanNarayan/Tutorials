"""
HalfSyncHalfAsync Pattern (11-posa)
Theme: Event loops and async dispatch
Sync layer accepts requests; async layer processes them to simplify programming model.
"""
from __future__ import annotations

def _run() -> None:
    import queue
    sync_q: queue.Queue[str] = queue.Queue()
    def sync_stage(req: str) -> None:
        print(f"[Sync] enqueue {req}"); sync_q.put(req)
    def async_stage() -> None:
        item = sync_q.get()
        print(f"[Async] handle {item}")
    sync_stage("event-1"); async_stage()

def main() -> None:
    print("=== HalfSyncHalfAsync Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
