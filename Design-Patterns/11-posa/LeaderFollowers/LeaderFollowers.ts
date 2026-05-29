/*
 * LeaderFollowers Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Leader thread accepts work; follower threads process it to reduce contention.
 */
class LeaderFollowers {
  constructor() { this.queue = []; }
  accept(req) { console.log(`[Leader] accepted ${req}`); this.queue.push(req); }
  process() { while (this.queue.length) console.log(`[Follower] processing ${this.queue.shift()}`); }
}
function run(): void { const p = new LeaderFollowers(); p.accept("conn-1"); p.process(); }
function main() {
  console.log("=== LeaderFollowers Demo ===");
  run();
  console.log("=== Done ===");
}
main();
