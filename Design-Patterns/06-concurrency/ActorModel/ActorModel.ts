/*
 * ActorModel Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Encapsulate state behind actors that communicate only via asynchronous messages.
 */
class Actor {
  constructor(name) { this.name = name; this.mailbox = []; }
  send(msg) { this.mailbox.push(msg); }
  runOnce() { console.log(`[${this.name}] received ${this.mailbox.shift()}`); }
}
function run(): void { const a = new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }
function main() {
  console.log("=== ActorModel Demo ===");
  run();
  console.log("=== Done ===");
}
main();
