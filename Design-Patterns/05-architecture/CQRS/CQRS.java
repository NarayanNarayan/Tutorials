/*
 * CQRS Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate read models (queries) from write models (commands).
 */
public class CQRS {
static class CommandBus { void dispatch(String cmd, java.util.Map<String,Object> d){
        System.out.println("[CommandBus] "+cmd+" "+d); } }
    static class QueryBus { java.util.Map<String,String> ask(String q,String key){
        System.out.println("[QueryBus] "+q); java.util.Map<String,String> r=new java.util.HashMap<>(); r.put("name","Ada"); return r; } }
    static void run(){
        new CommandBus().dispatch("CreateUser", java.util.Map.of("id",1));
        System.out.println("Result: "+new QueryBus().ask("GetUser","1"));
    }
    public static void main(String[] args) {
        System.out.println("=== CQRS Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
