/*
 * GuardedSuspension Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Suspend execution until a condition becomes true, then proceed.
 */
public class GuardedSuspension {
static void run() throws Exception {
        final java.util.List<Integer> buffer=new java.util.ArrayList<>();
        final Object lock=new Object();
        Thread consumer=new Thread(()->{ synchronized(lock){ while(buffer.isEmpty()){ System.out.println("[Consumer] waiting"); try{lock.wait();}catch(Exception e){} }
            System.out.println("[Consumer] got "+buffer.remove(0)); } });
        Thread producer=new Thread(()->{ try{Thread.sleep(20);}catch(Exception e){} synchronized(lock){ buffer.add(99); System.out.println("[Producer] produced 99"); lock.notify(); } });
        consumer.start(); producer.start(); consumer.join();
    }
    public static void main(String[] args) {
        System.out.println("=== GuardedSuspension Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
