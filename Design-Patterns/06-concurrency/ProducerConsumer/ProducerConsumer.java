/*
 * ProducerConsumer Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Decouple data production from consumption via a shared buffer.
 */
public class ProducerConsumer {
static void run() throws Exception {
        java.util.concurrent.ArrayBlockingQueue<String> q=new java.util.concurrent.ArrayBlockingQueue<>(2);
        Thread p=new Thread(()->{ for(int i=0;i<3;i++){ try{ q.put("task-"+i); System.out.println("[Producer] task-"+i);}catch(Exception e){} } });
        Thread c=new Thread(()->{ for(int i=0;i<3;i++){ try{ System.out.println("[Consumer] "+q.take()); }catch(Exception e){} } });
        p.start(); c.start(); p.join(); c.join();
    }
    public static void main(String[] args) {
        System.out.println("=== ProducerConsumer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
