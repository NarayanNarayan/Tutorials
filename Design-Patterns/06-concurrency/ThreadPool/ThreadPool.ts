/*
 * ThreadPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse a fixed set of worker threads to execute many short tasks.
 */
function run(): void {
  const tasks = [0, 1, 2, 3];
  tasks.forEach(n => console.log(`[Worker] task ${n}`));
  tasks.forEach(n => console.log(`[Pool] done-${n}`));
}
function main() {
  console.log("=== ThreadPool Demo ===");
  run();
  console.log("=== Done ===");
}
main();
