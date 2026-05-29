/*
 * EventDriven Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Components communicate by producing and consuming events asynchronously.
 */
class EventBus {
  constructor() { this.handlers = {}; }
  subscribe(topic, fn) { (this.handlers[topic] ||= []).push(fn); }
  publish(topic, payload) {
    console.log(`[Bus] publish ${topic}`, payload);
    (this.handlers[topic] || []).forEach(fn => fn(payload));
  }
}
function run(): void {
  const bus = new EventBus();
  bus.subscribe("order.placed", p => console.log("[Billing] charge", p.amount));
  bus.subscribe("order.placed", p => console.log("[Email] notify", p.id));
  bus.publish("order.placed", { id: 7, amount: 50 });
}
function main() {
  console.log("=== EventDriven Demo ===");
  run();
  console.log("=== Done ===");
}
main();
