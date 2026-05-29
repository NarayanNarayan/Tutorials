/**
 * Demonstrates Async Iterators in TypeScript
 *
 * Key concepts:
 * - AsyncIterable and AsyncIterator
 * - for await...of loops
 * - Async generator functions
 */

async function* generatePages(totalPages: number): AsyncGenerator<{ page: number; items: string[] }> {
  for (let page = 1; page <= totalPages; page++) {
    await new Promise((r) => setTimeout(r, 30));
    yield {
      page,
      items: [`item-${page}-a`, `item-${page}-b`],
    };
  }
}

async function collectAll<T>(source: AsyncIterable<T>): Promise<T[]> {
  const results: T[] = [];
  for await (const item of source) {
    results.push(item);
  }
  return results;
}

async function demonstrateAsyncGenerator(): Promise<void> {
  console.log("--- Async Generator ---");

  for await (const page of generatePages(3)) {
    console.log(`  page ${page.page}: ${page.items.join(", ")}`);
  }
  console.log();
}

async function demonstrateCollectAll(): Promise<void> {
  console.log("--- Collect Async Iterable ---");

  const pages = await collectAll(generatePages(2));
  console.log(`  collected ${pages.length} pages`);
  console.log();
}

async function main(): Promise<void> {
  console.log("=== Async Iterators ===\n");
  await demonstrateAsyncGenerator();
  await demonstrateCollectAll();
}

main();
