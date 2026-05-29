/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog {
  constructor() { this.ids = []; }
  add(id) { this.ids.push(id); }
  [Symbol.iterator]() { let i = 0; const data = this.ids; return { next: () => (i < data.length ? { value: data[i++], done: false } : { value: undefined, done: true }) }; }
}
function main() { console.log("=== Iterator Demo ==="); const backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (const id of backlog) console.log(`Dispatch ${id}`); console.log("=== Done ==="); }
main();
