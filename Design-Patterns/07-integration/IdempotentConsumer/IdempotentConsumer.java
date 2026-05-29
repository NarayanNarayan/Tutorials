/*
 * IdempotentConsumer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Process the same message multiple times without duplicate side effects.
 */
public class IdempotentConsumer {
static class IdempotentConsumer {
        java.util.Set<String> seen=new java.util.HashSet<>();
        void handle(String id,String body){
            if(seen.contains(id)){ System.out.println("[Consumer] duplicate "+id); return; }
            seen.add(id); System.out.println("[Consumer] processed "+id); }
    }
    static void run(){ IdempotentConsumer c=new IdempotentConsumer(); c.handle("m-1","pay"); c.handle("m-1","pay"); }
    public static void main(String[] args) {
        System.out.println("=== IdempotentConsumer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
