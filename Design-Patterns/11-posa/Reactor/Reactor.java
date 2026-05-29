/*
 * Reactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Demultiplex events synchronously and dispatch to handlers (reactive event loop).
 */
public class Reactor {
static class Reactor {
        static java.util.Map<String,Runnable> handlers=new java.util.HashMap<>();
        static void register(String e, Runnable h){ handlers.put(e,h); }
        static void dispatch(String e){ System.out.println("[Reactor] demux "+e); handlers.get(e).run(); }
    }
    static void run(){
        Reactor.register("read", ()->System.out.println("[Handler] socket readable"));
        Reactor.dispatch("read");
    }
    public static void main(String[] args) {
        System.out.println("=== Reactor Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
