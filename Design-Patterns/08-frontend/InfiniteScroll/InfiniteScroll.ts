/*
 * InfiniteScroll Pattern (08-frontend)
 * Theme: UI state and data flow
 * Load content incrementally as user scrolls near the end of a list.
 */
class PaginatedLoader {
  constructor(pageSize) { this.pageSize = pageSize; this.page = 0; this.data = [...Array(20)].map((_, i) => i + 1); }
  loadMore() {
    const start = this.page * this.pageSize;
    const chunk = this.data.slice(start, start + this.pageSize);
    this.page++;
    console.log(`[Scroll] loaded page ${this.page} items=${chunk}`);
    return chunk;
  }
}
function run(): void { const l = new PaginatedLoader(5); l.loadMore(); l.loadMore(); }
function main() {
  console.log("=== InfiniteScroll Demo ===");
  run();
  console.log("=== Done ===");
}
main();
