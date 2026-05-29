/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface OrderState { next(c: OrderContext): void; name(): string; }
class Created implements OrderState { next(c: OrderContext): void { c.state = new Paid(); } name(): string { return "Created"; } }
class Paid implements OrderState { next(c: OrderContext): void { c.state = new Shipped(); } name(): string { return "Paid"; } }
class Shipped implements OrderState { next(_: OrderContext): void { console.log("Already final state"); } name(): string { return "Shipped"; } }
class OrderContext { state: OrderState = new Created(); advance(): void { console.log(`State: ${this.state.name()}`); this.state.next(this); } }
function main(): void { console.log("=== State Demo ==="); const o = new OrderContext(); o.advance(); o.advance(); o.advance(); console.log("=== Done ==="); }
main();
