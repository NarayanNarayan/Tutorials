/*
 * Broker Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Decouple clients and servers by routing requests through an intermediary.
 */
public class Broker {
interface Service { String handle(String m); }
    static class EchoService implements Service { public String handle(String m){ return "echo:"+m; } }
    static class Broker {
        java.util.Map<String,Service> services=new java.util.HashMap<>();
        void register(String n,Service s){ services.put(n,s); }
        String call(String n,String a){ System.out.println("[Broker] route -> "+n); return services.get(n).handle(a); }
    }
    static void run(){
        Broker b=new Broker(); b.register("echo", new EchoService());
        System.out.println("[Client] "+b.call("echo","hi"));
    }
    public static void main(String[] args) {
        System.out.println("=== Broker Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
