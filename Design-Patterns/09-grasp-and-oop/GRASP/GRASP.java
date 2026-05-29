/*
 * GRASP Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.
 */
public class GRASP {
static class Order { double total(){ return 25.0; } }
    static class OrderController { void checkout(Order o){ System.out.printf("[Controller] checkout total=$%.2f%n", o.total()); } }
    static void run(){ new OrderController().checkout(new Order()); }
    public static void main(String[] args) {
        System.out.println("=== GRASP Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
