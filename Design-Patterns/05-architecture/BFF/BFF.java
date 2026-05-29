/*
 * BFF Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Backend for Frontend — tailor API per client type (web, mobile, IoT).
 */
public class BFF {
static class Services { static java.util.Map<String,Object> user(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("name","Ada"); return m; }
        static int orders(int uid){ return 1; } }
    static class MobileBFF { java.util.Map<String,Object> dashboard(int uid){
        java.util.Map<String,Object> agg=new java.util.HashMap<>();
        agg.put("userName","Ada"); agg.put("orderCount",1);
        System.out.println("[BFF] mobile dashboard "+agg); return agg; } }
    static void run(){ new MobileBFF().dashboard(1); }
    public static void main(String[] args) {
        System.out.println("=== BFF Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
