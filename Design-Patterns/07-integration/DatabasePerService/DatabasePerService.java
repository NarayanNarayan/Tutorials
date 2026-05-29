/*
 * DatabasePerService Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Each microservice owns its private database; no direct cross-service DB access.
 */
public class DatabasePerService {
static class OrdersDb { static java.util.Map<Integer,String> data=new java.util.HashMap<>();
        static void save(int id){ data.put(id,"pending"); System.out.println("[OrdersDB] saved "+id); } }
    static class InventoryDb { static java.util.Map<String,Integer> stock=new java.util.HashMap<>();
        static void reserve(String sku){ stock.put(sku,9); System.out.println("[InventoryDB] reserved "+sku); } }
    static void run(){ OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }
    public static void main(String[] args) {
        System.out.println("=== DatabasePerService Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
