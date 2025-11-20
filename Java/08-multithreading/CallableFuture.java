import java.util.concurrent.*;
import java.util.*;

/**
 * Demonstrates Callable and Future
 * 
 * Callable: Like Runnable but can return value and throw exceptions
 * Future: Represents result of asynchronous computation
 * 
 * Use cases:
 * - Need return value from thread
 * - Need to handle exceptions
 * - Need to check if task completed
 */
public class CallableFuture {
    
    public static void main(String[] args) throws Exception {
        System.out.println("=== Callable and Future Examples ===\n");
        
        demonstrateBasicCallable();
        demonstrateMultipleFutures();
        demonstrateFutureMethods();
        demonstrateExceptionHandling();
    }
    
    private static void demonstrateBasicCallable() throws Exception {
        System.out.println("--- Basic Callable ---");
        
        ExecutorService executor = Executors.newFixedThreadPool(2);
        
        // Callable returns value
        Callable<String> task = () -> {
            Thread.sleep(1000);
            return "Task completed";
        };
        
        Future<String> future = executor.submit(task);
        
        // Get result (blocks until ready)
        String result = future.get();
        System.out.println("Result: " + result);
        
        executor.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateMultipleFutures() throws Exception {
        System.out.println("--- Multiple Futures ---");
        
        ExecutorService executor = Executors.newFixedThreadPool(3);
        
        List<Future<Integer>> futures = new ArrayList<>();
        
        // Submit multiple tasks
        for (int i = 1; i <= 5; i++) {
            final int num = i;
            Future<Integer> future = executor.submit(() -> {
                Thread.sleep(1000);
                return num * num;
            });
            futures.add(future);
        }
        
        // Get results
        for (Future<Integer> future : futures) {
            System.out.println("Square: " + future.get());
        }
        
        executor.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateFutureMethods() throws Exception {
        System.out.println("--- Future Methods ---");
        
        ExecutorService executor = Executors.newFixedThreadPool(1);
        
        Future<String> future = executor.submit(() -> {
            Thread.sleep(2000);
            return "Done";
        });
        
        // Check if done
        System.out.println("Is done: " + future.isDone());
        
        // Cancel (if not started)
        // future.cancel(true);
        
        // Get with timeout
        try {
            String result = future.get(1, TimeUnit.SECONDS);
            System.out.println("Result: " + result);
        } catch (TimeoutException e) {
            System.out.println("Timeout occurred");
        }
        
        // Wait for completion
        while (!future.isDone()) {
            System.out.println("Waiting...");
            Thread.sleep(500);
        }
        
        System.out.println("Final result: " + future.get());
        
        executor.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateExceptionHandling() {
        System.out.println("--- Exception Handling ---");
        
        ExecutorService executor = Executors.newFixedThreadPool(1);
        
        // Callable that throws exception
        Callable<String> task = () -> {
            throw new RuntimeException("Task failed");
        };
        
        Future<String> future = executor.submit(task);
        
        try {
            String result = future.get();
            System.out.println("Result: " + result);
        } catch (ExecutionException e) {
            System.out.println("Exception caught: " + e.getCause().getMessage());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        executor.shutdown();
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Callable can return value and throw exceptions
 * 2. Future represents asynchronous result
 * 3. get() blocks until result is available
 * 4. get(timeout) throws TimeoutException if timeout
 * 5. isDone() checks if task completed
 * 6. cancel() cancels task
 * 7. ExecutionException wraps exceptions from Callable
 * 8. Use with ExecutorService
 * 9. Better than Runnable when you need return value
 * 10. Can handle exceptions properly
 */

