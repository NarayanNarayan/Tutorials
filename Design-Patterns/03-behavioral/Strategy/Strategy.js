/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
class OrderCalculator { constructor(strategy) { this.strategy = strategy; } set(strategy) { this.strategy = strategy; } checkout(total) { return this.strategy.apply(total); } }
const noDiscount = { apply: (total) => total };
const vipDiscount = { apply: (total) => total * 0.9 };
function main() { console.log("=== Strategy Demo ==="); const c = new OrderCalculator(noDiscount); console.log("Regular:", c.checkout(200)); c.set(vipDiscount); console.log("VIP:", c.checkout(200)); console.log("=== Done ==="); }
main();
