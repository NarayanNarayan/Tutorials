/*
 * LeaderFollowers Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Leader thread accepts work; follower threads process it to reduce contention.
 */
public class LeaderFollowers {
static class LeaderFollowers {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        void accept(String r){ System.out.println("[Leader] accepted "+r); q.add(r); }
        void process(){ while(!q.isEmpty()) System.out.println("[Follower] processing "+q.poll()); }
    }
    static void run(){ LeaderFollowers p=new LeaderFollowers(); p.accept("conn-1"); p.process(); }
    public static void main(String[] args) {
        System.out.println("=== LeaderFollowers Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
