"""
ThreadPool Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Reuse a fixed set of worker threads to execute many short tasks.
"""
from __future__ import annotations

def _run() -> None:
    from concurrent.futures import ThreadPoolExecutor
    def work(n: int) -> str:
        print(f"[Worker] task {n}"); return f"done-{n}"
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [pool.submit(work, i) for i in range(4)]
        for f in futures: print(f"[Pool] {f.result()}")

def main() -> None:
    print("=== ThreadPool Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
