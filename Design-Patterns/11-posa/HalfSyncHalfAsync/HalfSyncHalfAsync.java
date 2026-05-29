/*
 * HalfSyncHalfAsync Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Sync layer accepts requests; async layer processes them to simplify programming model.
 */
public class HalfSyncHalfAsync {
static void run() {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        String req="event-1";
        System.out.println("[Sync] enqueue "+req); q.add(req);
        System.out.println("[Async] handle "+q.poll());
    }
    public static void main(String[] args) {
        System.out.println("=== HalfSyncHalfAsync Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
