/*
 * ActiveObject Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Method calls execute asynchronously on a dedicated thread via request queue.
 */
public class ActiveObject {
static void run() throws Exception {
        java.util.concurrent.BlockingQueue<Runnable> q=new java.util.concurrent.LinkedBlockingQueue<>();
        Thread worker=new Thread(()->{ try{ q.take().run(); }catch(Exception e){} });
        worker.start();
        System.out.println("[ActiveObject] enqueue method");
        q.put(()->System.out.println("[ActiveObject] method runs on worker"));
        worker.join(100);
    }
    public static void main(String[] args) {
        System.out.println("=== ActiveObject Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
