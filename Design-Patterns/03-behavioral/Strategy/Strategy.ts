/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface DiscountStrategy { apply(total: number): number; }
class NoDiscount implements DiscountStrategy { apply(total: number): number { return total; } }
class VipDiscount implements DiscountStrategy { apply(total: number): number { return total * 0.9; } }
class OrderCalculator { constructor(private strategy: DiscountStrategy) {} set(strategy: DiscountStrategy): void { this.strategy = strategy; } checkout(total: number): number { return this.strategy.apply(total); } }
function main(): void { console.log("=== Strategy Demo ==="); const c = new OrderCalculator(new NoDiscount()); console.log("Regular:", c.checkout(200)); c.set(new VipDiscount()); console.log("VIP:", c.checkout(200)); console.log("=== Done ==="); }
main();
