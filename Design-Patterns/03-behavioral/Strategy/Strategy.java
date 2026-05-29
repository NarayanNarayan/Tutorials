/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface DiscountStrategy { double apply(double total); }
class NoDiscount implements DiscountStrategy { public double apply(double total){ return total; } }
class VipDiscount implements DiscountStrategy { public double apply(double total){ return total * 0.9; } }
class OrderCalculator { private DiscountStrategy strategy; OrderCalculator(DiscountStrategy s){ strategy=s; } void set(DiscountStrategy s){ strategy=s; } double checkout(double total){ return strategy.apply(total); } }
public class Strategy { public static void main(String[] args){ System.out.println("=== Strategy Demo ==="); OrderCalculator c = new OrderCalculator(new NoDiscount()); System.out.println("Regular: " + c.checkout(200)); c.set(new VipDiscount()); System.out.println("VIP: " + c.checkout(200)); System.out.println("=== Done ==="); } }
