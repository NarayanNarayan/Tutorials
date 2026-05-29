/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog implements Iterable<string> {
  private ids: string[] = [];
  add(id: string): void { this.ids.push(id); }
  [Symbol.iterator](): Iterator<string> {
    let i = 0;
    const data = this.ids;
    return { next: (): IteratorResult<string> => (i < data.length ? { value: data[i++], done: false } : { value: undefined as never, done: true }) };
  }
}
function main(): void { console.log("=== Iterator Demo ==="); const backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (const id of backlog) console.log(`Dispatch ${id}`); console.log("=== Done ==="); }
main();
