/*
 * EventSourcing Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Persist state as a sequence of events rather than current snapshot only.
 */
class Account {
  apply(events) {
    let balance = 0;
    for (const [kind, amt] of events) balance += kind === "Deposited" ? amt : -amt;
    console.log(`[EventSourcing] rebuilt balance=$${balance}`);
  }
}
function run(): void {
  const log = [["Deposited", 100], ["Withdrawn", 30]];
  log.forEach(e => console.log(`[Store] append ${e[0]} $${e[1]}`));
  new Account().apply(log);
}
function main() {
  console.log("=== EventSourcing Demo ===");
  run();
  console.log("=== Done ===");
}
main();
