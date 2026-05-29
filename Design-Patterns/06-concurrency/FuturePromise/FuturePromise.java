/*
 * FuturePromise Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Represent a result that will be available asynchronously.
 */
public class FuturePromise {
static void run() throws Exception {
        java.util.concurrent.FutureTask<String> task=new java.util.concurrent.FutureTask<>(()->{
            System.out.println("[Async] computed"); return "data"; });
        new Thread(task).start();
        System.out.println("[Promise] resolved: "+task.get());
    }
    public static void main(String[] args) {
        System.out.println("=== FuturePromise Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
