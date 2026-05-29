/*
 * ReadWriteLock Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Allow multiple concurrent readers or one exclusive writer.
 */
function run(): void {
  let value = 0;
  [0, 1].forEach(i => console.log(`[Reader-${i}] value=${value}`));
  value = 42; console.log(`[Writer] set value=${value}`);
}
function main() {
  console.log("=== ReadWriteLock Demo ===");
  run();
  console.log("=== Done ===");
}
main();
