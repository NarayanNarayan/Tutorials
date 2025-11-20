import java.util.concurrent.*;
import java.util.function.*;

/**
 * Demonstrates CompletableFuture
 * 
 * CompletableFuture: Advanced asynchronous programming
 * 
 * Features:
 * - Chain async operations
 * - Combine multiple futures
 * - Handle exceptions
 * - Non-blocking operations
 */
public class CompletableFuture {
    
    public static void main(String[] args) throws Exception {
        System.out.println("=== CompletableFuture Examples ===\n");
        
        demonstrateBasicCompletableFuture();
        demonstrateChaining();
        demonstrateCombining();
        demonstrateExceptionHandling();
        demonstrateAsyncMethods();
    }
    
    private static void demonstrateBasicCompletableFuture() throws Exception {
        System.out.println("--- Basic CompletableFuture ---");
        
        // Create and complete
        java.util.concurrent.CompletableFuture<String> future = 
            java.util.concurrent.CompletableFuture.supplyAsync(() -> {
                try {
                    Thread.sleep(1000);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
                return "Hello";
            });
        
        // Get result
        String result = future.get();
        System.out.println("Result: " + result);
        
        // Then apply
        java.util.concurrent.CompletableFuture<String> upper = future.thenApply(String::toUpperCase);
        System.out.println("Upper: " + upper.get());
        
        System.out.println();
    }
    
    private static void demonstrateChaining() throws Exception {
        System.out.println("--- Chaining Operations ---");
        
        java.util.concurrent.CompletableFuture<String> future = 
            java.util.concurrent.CompletableFuture
                .supplyAsync(() -> "Hello")
                .thenApply(s -> s + " World")
                .thenApply(String::toUpperCase)
                .thenApply(s -> s + "!");
        
        System.out.println("Chained result: " + future.get());
        
        // Then accept (consumer)
        java.util.concurrent.CompletableFuture<Void> voidFuture = 
            java.util.concurrent.CompletableFuture
                .supplyAsync(() -> "Result")
                .thenAccept(System.out::println);
        
        voidFuture.get();
        
        System.out.println();
    }
    
    private static void demonstrateCombining() throws Exception {
        System.out.println("--- Combining Futures ---");
        
        java.util.concurrent.CompletableFuture<String> future1 = 
            java.util.concurrent.CompletableFuture.supplyAsync(() -> "Hello");
        
        java.util.concurrent.CompletableFuture<String> future2 = 
            java.util.concurrent.CompletableFuture.supplyAsync(() -> "World");
        
        // Combine with thenCombine
        java.util.concurrent.CompletableFuture<String> combined = 
            future1.thenCombine(future2, (s1, s2) -> s1 + " " + s2);
        
        System.out.println("Combined: " + combined.get());
        
        // All of
        java.util.concurrent.CompletableFuture<String> all = 
            java.util.concurrent.CompletableFuture.allOf(future1, future2)
                .thenApply(v -> "All completed");
        
        System.out.println("All of: " + all.get());
        
        System.out.println();
    }
    
    private static void demonstrateExceptionHandling() {
        System.out.println("--- Exception Handling ---");
        
        java.util.concurrent.CompletableFuture<String> future = 
            java.util.concurrent.CompletableFuture
                .supplyAsync(() -> {
                    throw new RuntimeException("Error occurred");
                })
                .exceptionally(ex -> "Handled: " + ex.getMessage())
                .thenApply(s -> s.toUpperCase());
        
        try {
            System.out.println("Result: " + future.get());
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        System.out.println();
    }
    
    private static void demonstrateAsyncMethods() throws Exception {
        System.out.println("--- Async Methods ---");
        
        // Run async
        java.util.concurrent.CompletableFuture<Void> runAsync = 
            java.util.concurrent.CompletableFuture.runAsync(() -> {
                System.out.println("Running async");
            });
        
        runAsync.get();
        
        // Supply async
        java.util.concurrent.CompletableFuture<String> supplyAsync = 
            java.util.concurrent.CompletableFuture.supplyAsync(() -> "Async result");
        
        System.out.println("Supply async: " + supplyAsync.get());
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. CompletableFuture for advanced async programming
 * 2. Chain operations with thenApply, thenAccept, thenRun
 * 3. Combine futures with thenCombine, allOf, anyOf
 * 4. Handle exceptions with exceptionally
 * 5. Non-blocking operations
 * 6. Can use custom Executor
 * 7. Better than Future for complex async flows
 * 8. Supports functional programming style
 * 9. Can compose multiple async operations
 * 10. Production-ready async programming
 */

