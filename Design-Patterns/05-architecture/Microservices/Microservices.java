/*
 * Microservices Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Structure an application as a collection of loosely coupled, independently deployable services.
 */
public class Microservices {
static class OrdersService { static java.util.Map<String,Object> create(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("orderId",id); m.put("status","created"); return m; } }
    static class InventoryService { static java.util.Map<String,Object> reserve(String sku){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("sku",sku); m.put("reserved",true); return m; } }
    static void run(){
        System.out.println("[HTTP] POST /orders"); OrdersService.create(1);
        System.out.println("[HTTP] POST /inventory"); InventoryService.reserve("WIDGET");
    }
    public static void main(String[] args) {
        System.out.println("=== Microservices Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
