/*
 * RetryWithBackoff Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Retry failed operations with increasing delays to avoid overwhelming systems.
 */
function run(): void {
  let attempts = 0, delay = 100;
  const flaky = () => { attempts++; if (attempts < 3) throw new Error("timeout"); };
  while (attempts < 4) {
    try { flaky(); console.log(`[Retry] success on attempt ${attempts}`); break; }
    catch (e) { console.log(`[Retry] attempt ${attempts} failed, wait ${delay}ms`); delay *= 2; }
  }
}
function main() {
  console.log("=== RetryWithBackoff Demo ===");
  run();
  console.log("=== Done ===");
}
main();
