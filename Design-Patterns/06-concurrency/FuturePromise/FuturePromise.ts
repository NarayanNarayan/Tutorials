/*
 * FuturePromise Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Represent a result that will be available asynchronously.
 */
function run(): void {
  let result = null;
  const asyncWork = () => { result = "data"; console.log("[Async] computed"); };
  asyncWork();
  const then = cb => cb(result);
  then(v => console.log(`[Promise] resolved: ${v}`));
}
function main() {
  console.log("=== FuturePromise Demo ===");
  run();
  console.log("=== Done ===");
}
main();
