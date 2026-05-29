/*
 * ThreadPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse a fixed set of worker threads to execute many short tasks.
 */
public class ThreadPool {
static void run() {
        java.util.concurrent.ExecutorService pool=java.util.concurrent.Executors.newFixedThreadPool(2);
        java.util.List<java.util.concurrent.Future<String>> fs=new java.util.ArrayList<>();
        for(int i=0;i<4;i++){ final int n=i; fs.add(pool.submit(()->{ System.out.println("[Worker] "+n); return "done-"+n; })); }
        for(var f: fs) try{ System.out.println("[Pool] "+f.get()); }catch(Exception e){}
        pool.shutdown();
    }
    public static void main(String[] args) {
        System.out.println("=== ThreadPool Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
