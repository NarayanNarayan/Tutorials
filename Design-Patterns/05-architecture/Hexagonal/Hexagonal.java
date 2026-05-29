/*
 * Hexagonal Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate core application logic from external systems via ports and adapters.
 */
public class Hexagonal {
interface UserPort { String find(int id); }
    static class InMemoryAdapter implements UserPort {
        public String find(int id){ System.out.println("[Adapter] find "+id); return "Ada"; }
    }
    static class ApiService { UserPort port; ApiService(UserPort p){port=p;}
        void handle(int id){ System.out.println("[API] user="+port.find(id)); } }
    static void run(){ new ApiService(new InMemoryAdapter()).handle(1); }
    public static void main(String[] args) {
        System.out.println("=== Hexagonal Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
