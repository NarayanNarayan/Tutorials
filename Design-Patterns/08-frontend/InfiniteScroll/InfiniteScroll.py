"""
InfiniteScroll Pattern (08-frontend)
Theme: UI state and data flow
Load content incrementally as user scrolls near the end of a list.
"""
from __future__ import annotations

def _run() -> None:
    class PaginatedLoader:
        def __init__(self, page_size: int) -> None:
            self.page_size, self.page = page_size, 0
            self.data = list(range(1, 21))
        def load_more(self) -> list[int]:
            start = self.page * self.page_size
            chunk = self.data[start:start + self.page_size]
            self.page += 1
            print(f"[Scroll] loaded page {self.page} items={chunk}"); return chunk
    loader = PaginatedLoader(5)
    loader.load_more(); loader.load_more()

def main() -> None:
    print("=== InfiniteScroll Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
