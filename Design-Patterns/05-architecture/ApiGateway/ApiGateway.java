/*
 * ApiGateway Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Single entry point routing client requests to appropriate backend services.
 */
public class ApiGateway {
static class Backend { static String users(){ return "users-service"; } static String orders(){ return "orders-service"; } }
    static class ApiGateway { String route(String path){
        String out=path.startsWith("/users")?Backend.users():path.startsWith("/orders")?Backend.orders():"404";
        System.out.println("[Gateway] "+path+" -> "+out); return out; } }
    static void run(){ ApiGateway gw=new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }
    public static void main(String[] args) {
        System.out.println("=== ApiGateway Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
