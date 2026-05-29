/*
 * ActorModel Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Encapsulate state behind actors that communicate only via asynchronous messages.
 */
public class ActorModel {
static class Actor {
        String name; java.util.Queue<String> mailbox=new java.util.LinkedList<>();
        void send(String m){ mailbox.add(m); }
        void runOnce(){ System.out.println("["+name+"] received "+mailbox.poll()); }
    }
    static void run(){ Actor a=new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }
    public static void main(String[] args) {
        System.out.println("=== ActorModel Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
