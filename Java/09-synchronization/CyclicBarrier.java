import java.util.concurrent.CyclicBarrier;

/**
 * Demonstrates CyclicBarrier
 * 
 * CyclicBarrier: Synchronizes threads at barrier points
 * 
 * Features:
 * - Reusable (unlike CountDownLatch)
 * - All threads wait at barrier
 * - Optional barrier action
 * 
 * Use cases:
 * - Parallel processing with synchronization points
 * - Divide work into phases
 */
public class CyclicBarrier {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== CyclicBarrier Examples ===\n");
        
        demonstrateBasicCyclicBarrier();
        demonstrateBarrierAction();
        demonstrateMultiplePhases();
    }
    
    private static void demonstrateBasicCyclicBarrier() throws InterruptedException {
        System.out.println("--- Basic CyclicBarrier ---");
        
        CyclicBarrier barrier = new CyclicBarrier(3);
        
        Thread[] threads = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    System.out.println("Thread " + id + " reached barrier");
                    barrier.await(); // Wait for all threads
                    System.out.println("Thread " + id + " passed barrier");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateBarrierAction() throws InterruptedException {
        System.out.println("--- Barrier Action ---");
        
        // Barrier action runs when all threads reach barrier
        CyclicBarrier barrier = new CyclicBarrier(3, () -> {
            System.out.println("All threads reached barrier - executing barrier action");
        });
        
        Thread[] threads = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    System.out.println("Thread " + id + " working...");
                    Thread.sleep(1000);
                    System.out.println("Thread " + id + " reached barrier");
                    barrier.await();
                    System.out.println("Thread " + id + " continuing");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateMultiplePhases() throws InterruptedException {
        System.out.println("--- Multiple Phases (Reusable) ---");
        
        CyclicBarrier barrier = new CyclicBarrier(3);
        
        Thread[] threads = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    // Phase 1
                    System.out.println("Thread " + id + " - Phase 1");
                    barrier.await();
                    
                    // Phase 2
                    System.out.println("Thread " + id + " - Phase 2");
                    barrier.await();
                    
                    // Phase 3
                    System.out.println("Thread " + id + " - Phase 3");
                    barrier.await();
                    
                    System.out.println("Thread " + id + " - All phases complete");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. CyclicBarrier synchronizes threads at barrier
 * 2. await() blocks until all threads reach barrier
 * 3. Reusable (unlike CountDownLatch)
 * 4. Optional barrier action runs when barrier is reached
 * 5. Good for parallel processing with phases
 * 6. All threads must reach barrier to proceed
 * 7. Can handle multiple phases
 * 8. Useful for divide-and-conquer algorithms
 * 9. Can reset barrier
 * 10. Better than CountDownLatch for reusable synchronization
 */

