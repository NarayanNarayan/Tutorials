/*
 * OptimisticUI Pattern (08-frontend)
 * Theme: UI state and data flow
 * Update UI immediately assuming success; rollback on failure.
 */
function run(): void {
  let likes = 10;
  const prev = likes; likes++;
  console.log(`[UI] optimistic likes=${likes}`);
  likes = prev;
  console.log(`[UI] rollback likes=${likes}`);
}
function main() {
  console.log("=== OptimisticUI Demo ===");
  run();
  console.log("=== Done ===");
}
main();
