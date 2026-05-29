/*
 * EventDriven Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Components communicate by producing and consuming events asynchronously.
 */
public class EventDriven {
static class EventBus {
        static java.util.Map<String,java.util.List<java.util.function.Consumer<java.util.Map<String,Object>>>> handlers=new java.util.HashMap<>();
        static void subscribe(String t, java.util.function.Consumer<java.util.Map<String,Object>> h){
            handlers.computeIfAbsent(t,k->new java.util.ArrayList<>()).add(h); }
        static void publish(String t, java.util.Map<String,Object> p){
            System.out.println("[Bus] publish "+t);
            for(var h: handlers.getOrDefault(t,java.util.Collections.emptyList())) h.accept(p);
        }
    }
    static void run(){
        EventBus.subscribe("order.placed", p->System.out.println("[Billing] charge"));
        EventBus.subscribe("order.placed", p->System.out.println("[Email] notify"));
        java.util.Map<String,Object> payload=new java.util.HashMap<>(); payload.put("id",7);
        EventBus.publish("order.placed", payload);
    }
    public static void main(String[] args) {
        System.out.println("=== EventDriven Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
