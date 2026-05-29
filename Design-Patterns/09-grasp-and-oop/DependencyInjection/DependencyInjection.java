/*
 * DependencyInjection Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Supply dependencies from outside rather than creating them inside a class.
 */
public class DependencyInjection {
interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class OrderService { Logger logger; OrderService(Logger l){logger=l;}
        void place(int id){ logger.info("placed order "+id); } }
    static void run(){ new OrderService(new ConsoleLogger()).place(42); }
    public static void main(String[] args) {
        System.out.println("=== DependencyInjection Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
