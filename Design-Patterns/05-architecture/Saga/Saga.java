/*
 * Saga Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Manage distributed transactions as a sequence of local transactions with compensations.
 */
public class Saga {
static class OrderSaga {
        boolean reserved=false;
        void run(){ try{ reserve(); charge(); confirm(); } catch(Exception e){ compensate(); } }
        void reserve(){ System.out.println("[Saga] reserve"); reserved=true; }
        void charge(){ System.out.println("[Saga] charge (fail)"); throw new RuntimeException("declined"); }
        void confirm(){ System.out.println("[Saga] confirm"); }
        void compensate(){ System.out.println("[Saga] compensate: release inventory"); }
    }
    static void run(){ new OrderSaga().run(); }
    public static void main(String[] args) {
        System.out.println("=== Saga Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
