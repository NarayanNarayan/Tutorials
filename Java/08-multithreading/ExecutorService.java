import java.util.concurrent.*;

/**
 * Demonstrates ExecutorService for thread pool management
 * 
 * ExecutorService: Manages thread pools and task execution
 * 
 * Benefits:
 * - Reuses threads (better performance)
 * - Manages thread lifecycle
 * - Provides task queue
 * - Better resource management
 */
public class ExecutorService {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== ExecutorService Examples ===\n");
        
        demonstrateBasicExecutorService();
        demonstrateDifferentPools();
        demonstrateSubmitAndExecute();
        demonstrateShutdown();
        demonstrateScheduledExecutor();
    }
    
    private static void demonstrateBasicExecutorService() {
        System.out.println("--- Basic ExecutorService ---");
        
        java.util.concurrent.ExecutorService executor = 
            java.util.concurrent.Executors.newFixedThreadPool(3);
        
        for (int i = 0; i < 5; i++) {
            final int taskId = i;
            executor.submit(() -> {
                System.out.println("Task " + taskId + " running in " + 
                                 Thread.currentThread().getName());
                try {
                    Thread.sleep(1000);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
        }
        
        executor.shutdown();
        try {
            executor.awaitTermination(5, TimeUnit.SECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    private static void demonstrateDifferentPools() {
        System.out.println("--- Different Thread Pools ---");
        
        // Fixed thread pool
        java.util.concurrent.ExecutorService fixed = 
            java.util.concurrent.Executors.newFixedThreadPool(5);
        System.out.println("Fixed thread pool created");
        
        // Cached thread pool (creates threads as needed)
        java.util.concurrent.ExecutorService cached = 
            java.util.concurrent.Executors.newCachedThreadPool();
        System.out.println("Cached thread pool created");
        
        // Single thread executor
        java.util.concurrent.ExecutorService single = 
            java.util.concurrent.Executors.newSingleThreadExecutor();
        System.out.println("Single thread executor created");
        
        // Work stealing pool (ForkJoinPool)
        java.util.concurrent.ExecutorService workStealing = 
            java.util.concurrent.Executors.newWorkStealingPool();
        System.out.println("Work stealing pool created");
        
        fixed.shutdown();
        cached.shutdown();
        single.shutdown();
        workStealing.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateSubmitAndExecute() {
        System.out.println("--- submit() vs execute() ---");
        
        java.util.concurrent.ExecutorService executor = 
            java.util.concurrent.Executors.newFixedThreadPool(2);
        
        // execute() - returns void, no result
        executor.execute(() -> System.out.println("Execute: Task running"));
        
        // submit() - returns Future, can get result
        Future<String> future = executor.submit(() -> {
            Thread.sleep(1000);
            return "Submit: Task completed";
        });
        
        try {
            System.out.println(future.get());
        } catch (ExecutionException e) {
            e.printStackTrace();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        executor.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateShutdown() {
        System.out.println("--- Shutdown Methods ---");
        
        java.util.concurrent.ExecutorService executor = 
            java.util.concurrent.Executors.newFixedThreadPool(2);
        
        executor.submit(() -> {
            try {
                Thread.sleep(1000);
                System.out.println("Task completed");
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });
        
        // shutdown() - graceful shutdown
        executor.shutdown();
        System.out.println("Shutdown initiated");
        
        // shutdownNow() - immediate shutdown
        // executor.shutdownNow(); // Would interrupt running tasks
        
        try {
            if (!executor.awaitTermination(2, TimeUnit.SECONDS)) {
                executor.shutdownNow();
            }
        } catch (InterruptedException e) {
            executor.shutdownNow();
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    private static void demonstrateScheduledExecutor() {
        System.out.println("--- ScheduledExecutorService ---");
        
        ScheduledExecutorService scheduler = 
            java.util.concurrent.Executors.newScheduledThreadPool(2);
        
        // Schedule task to run after delay
        scheduler.schedule(() -> {
            System.out.println("Delayed task executed");
        }, 1, TimeUnit.SECONDS);
        
        // Schedule task to run periodically
        ScheduledFuture<?> periodic = scheduler.scheduleAtFixedRate(() -> {
            System.out.println("Periodic task");
        }, 0, 1, TimeUnit.SECONDS);
        
        try {
            Thread.sleep(3000);
            periodic.cancel(false);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        scheduler.shutdown();
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. ExecutorService manages thread pools
 * 2. Reuses threads for better performance
 * 3. Types of pools:
 *    - newFixedThreadPool(n) - Fixed size
 *    - newCachedThreadPool() - Grows as needed
 *    - newSingleThreadExecutor() - Single thread
 *    - newWorkStealingPool() - Work stealing
 * 4. submit() returns Future
 * 5. execute() returns void
 * 6. shutdown() - graceful shutdown
 * 7. shutdownNow() - immediate shutdown
 * 8. ScheduledExecutorService for scheduled tasks
 * 9. Better than creating threads manually
 * 10. Production-ready approach
 */

