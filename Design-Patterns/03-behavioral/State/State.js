/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
class Created { next(c) { c.state = new Paid(); } name() { return "Created"; } }
class Paid { next(c) { c.state = new Shipped(); } name() { return "Paid"; } }
class Shipped { next() { console.log("Already final state"); } name() { return "Shipped"; } }
class OrderContext { constructor() { this.state = new Created(); } advance() { console.log(`State: ${this.state.name()}`); this.state.next(this); } }
function main() { console.log("=== State Demo ==="); const o = new OrderContext(); o.advance(); o.advance(); o.advance(); console.log("=== Done ==="); }
main();
