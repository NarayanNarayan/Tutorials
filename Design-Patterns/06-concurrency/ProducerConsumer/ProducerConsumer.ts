/*
 * ProducerConsumer Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Decouple data production from consumption via a shared buffer.
 */
function run(): void {
  const q = [];
  const producer = () => { for (let i = 0; i < 3; i++) { q.push(`task-${i}`); console.log(`[Producer] task-${i}`); } };
  const consumer = () => { while (q.length) console.log(`[Consumer] ${q.shift()}`); };
  producer(); consumer();
}
function main() {
  console.log("=== ProducerConsumer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
