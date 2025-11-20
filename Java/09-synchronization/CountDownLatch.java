import java.util.concurrent.CountDownLatch;

/**
 * Demonstrates CountDownLatch
 * 
 * CountDownLatch: Allows threads to wait until count reaches zero
 * 
 * Use cases:
 * - Wait for multiple threads to complete
 * - Start all threads at once
 * - Coordination between threads
 */
public class CountDownLatch {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== CountDownLatch Examples ===\n");
        
        demonstrateBasicCountDownLatch();
        demonstrateStartTogether();
        demonstrateMultipleStages();
    }
    
    private static void demonstrateBasicCountDownLatch() throws InterruptedException {
        System.out.println("--- Basic CountDownLatch ---");
        
        CountDownLatch latch = new CountDownLatch(3);
        
        Thread[] workers = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            workers[i] = new Thread(() -> {
                System.out.println("Worker " + id + " started");
                try {
                    Thread.sleep(1000);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
                System.out.println("Worker " + id + " finished");
                latch.countDown(); // Decrement count
            });
            workers[i].start();
        }
        
        System.out.println("Main thread waiting for workers...");
        latch.await(); // Wait until count reaches zero
        System.out.println("All workers completed!");
        
        System.out.println();
    }
    
    private static void demonstrateStartTogether() throws InterruptedException {
        System.out.println("--- Start All Threads Together ---");
        
        CountDownLatch startSignal = new CountDownLatch(1);
        CountDownLatch doneSignal = new CountDownLatch(5);
        
        // Create threads that wait for start signal
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    startSignal.await(); // Wait for start signal
                    System.out.println("Thread " + id + " started simultaneously");
                    Thread.sleep(500);
                    System.out.println("Thread " + id + " finished");
                    doneSignal.countDown();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
            threads[i].start();
        }
        
        System.out.println("All threads ready, starting...");
        Thread.sleep(1000);
        startSignal.countDown(); // Start all threads
        
        doneSignal.await(); // Wait for all to finish
        System.out.println("All threads completed");
        
        System.out.println();
    }
    
    private static void demonstrateMultipleStages() throws InterruptedException {
        System.out.println("--- Multiple Stages ---");
        
        CountDownLatch stage1 = new CountDownLatch(3);
        CountDownLatch stage2 = new CountDownLatch(3);
        
        // Stage 1 workers
        Thread[] stage1Workers = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            stage1Workers[i] = new Thread(() -> {
                System.out.println("Stage 1 - Worker " + id);
                stage1.countDown();
            });
            stage1Workers[i].start();
        }
        
        // Stage 2 workers (wait for stage 1)
        Thread[] stage2Workers = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            stage2Workers[i] = new Thread(() -> {
                try {
                    stage1.await(); // Wait for stage 1
                    System.out.println("Stage 2 - Worker " + id);
                    stage2.countDown();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
            stage2Workers[i].start();
        }
        
        stage2.await(); // Wait for stage 2
        System.out.println("All stages completed");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. CountDownLatch initialized with count
 * 2. countDown() decrements count
 * 3. await() blocks until count reaches zero
 * 4. Count cannot be reset (one-time use)
 * 5. Useful for waiting for multiple threads
 * 6. Can coordinate thread starts
 * 7. Good for multi-stage processing
 * 8. One-time synchronization point
 * 9. Cannot reuse (use CyclicBarrier for reuse)
 * 10. Simple and effective coordination mechanism
 */

