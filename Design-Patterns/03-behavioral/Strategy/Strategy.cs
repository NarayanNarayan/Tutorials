/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface IDiscountStrategy { double Apply(double total); }
sealed class NoDiscount : IDiscountStrategy { public double Apply(double total) => total; }
sealed class VipDiscount : IDiscountStrategy { public double Apply(double total) => total * 0.9; }
sealed class OrderCalculator(IDiscountStrategy strategy) {
    private IDiscountStrategy strategy = strategy;
    public void Set(IDiscountStrategy s) => strategy = s;
    public double Checkout(double total) => strategy.Apply(total);
}
Console.WriteLine("=== Strategy Demo ===");
var c = new OrderCalculator(new NoDiscount()); Console.WriteLine($"Regular: {c.Checkout(200)}");
c.Set(new VipDiscount()); Console.WriteLine($"VIP: {c.Checkout(200)}");
Console.WriteLine("=== Done ===");
