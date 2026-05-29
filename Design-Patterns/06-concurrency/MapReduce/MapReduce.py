"""
MapReduce Pattern (06-concurrency)
Theme: Parallel tasks and coordination
Process large datasets by map (transform) and reduce (aggregate) phases.
"""
from __future__ import annotations

def _run() -> None:
    words = ["hello", "world", "hello", "map", "reduce", "map"]
    mapped = [(w, 1) for w in words]
    print(f"[Map] emitted {len(mapped)} pairs")
    counts: dict[str, int] = {}
    for w, c in mapped:
        counts[w] = counts.get(w, 0) + c
    print(f"[Reduce] {counts}")

def main() -> None:
    print("=== MapReduce Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
