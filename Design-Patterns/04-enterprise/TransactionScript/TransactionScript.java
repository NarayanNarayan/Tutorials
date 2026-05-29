/*
 * TransactionScript Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Organize business logic as procedural scripts, one procedure per use case.
 */
public class TransactionScript {
static class ProcessOrderScript {
        static void run(int orderId, double amount){
            System.out.println("[TransactionScript] validate order "+orderId);
            System.out.println("[TransactionScript] charge $"+amount);
            System.out.println("[TransactionScript] send confirmation");
        }
    }
    static void run(){ ProcessOrderScript.run(99,120.50); }
    public static void main(String[] args) {
        System.out.println("=== TransactionScript Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
