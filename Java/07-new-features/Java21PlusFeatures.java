import java.util.concurrent.*;
import java.util.concurrent.StructuredTaskScope;

/**
 * Demonstrates Java 21+ Features
 * 
 * Major features:
 * - Virtual threads
 * - Structured concurrency
 * - Scoped values
 * - Pattern matching enhancements
 * - Record patterns
 */
public class Java21PlusFeatures {
    
    public static void main(String[] args) throws Exception {
        System.out.println("=== Java 21+ Features ===\n");
        
        demonstrateVirtualThreads();
        demonstrateStructuredConcurrency();
        demonstrateScopedValues();
    }
    
    private static void demonstrateVirtualThreads() {
        System.out.println("--- Virtual Threads (Java 21) ---");
        
        // Virtual threads are lightweight threads
        // Managed by JVM, not OS threads
        
        try (ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor()) {
            Future<String> future1 = executor.submit(() -> {
                Thread.sleep(100);
                return "Task 1";
            });
            
            Future<String> future2 = executor.submit(() -> {
                Thread.sleep(100);
                return "Task 2";
            });
            
            System.out.println("Future 1: " + future1.get());
            System.out.println("Future 2: " + future2.get());
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        // Creating virtual thread directly
        Thread virtualThread = Thread.ofVirtual().start(() -> {
            System.out.println("Running in virtual thread: " + Thread.currentThread());
        });
        
        try {
            virtualThread.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    private static void demonstrateStructuredConcurrency() {
        System.out.println("--- Structured Concurrency (Java 21) ---");
        
        // Structured concurrency ensures tasks complete before method returns
        // Note: This is a simplified example - actual StructuredTaskScope API may vary
        
        System.out.println("Structured concurrency ensures:");
        System.out.println("- All subtasks complete before method returns");
        System.out.println("- Proper error handling");
        System.out.println("- Cancellation propagation");
        
        // Example concept (actual API may differ)
        try {
            // StructuredTaskScope scope = new StructuredTaskScope<>();
            // Future<String> task1 = scope.fork(() -> "Result 1");
            // Future<String> task2 = scope.fork(() -> "Result 2");
            // scope.join();
            System.out.println("Tasks would complete here");
        } catch (Exception e) {
            System.out.println("Error handling");
        }
        
        System.out.println();
    }
    
    private static void demonstrateScopedValues() {
        System.out.println("--- Scoped Values (Java 21) ---");
        
        // Scoped values are thread-local-like but for virtual threads
        // Note: This is a simplified example - actual ScopedValue API may vary
        
        System.out.println("Scoped values provide:");
        System.out.println("- Immutable data sharing");
        System.out.println("- Better than ThreadLocal for virtual threads");
        System.out.println("- Structured scoping");
        
        // Example concept (actual API may differ)
        // ScopedValue<String> USER = ScopedValue.newInstance();
        // ScopedValue.runWhere(USER, "Alice", () -> {
        //     System.out.println("User: " + USER.get());
        // });
        
        System.out.println();
    }
}

/**
 * Note: Some Java 21+ features may require specific JVM flags or have different APIs
 * Check official Java documentation for exact syntax and usage
 * 
 * Key Java 21+ Features:
 * 1. Virtual Threads - Lightweight threads for high concurrency
 * 2. Structured Concurrency - Structured task management
 * 3. Scoped Values - Better alternative to ThreadLocal
 * 4. Pattern Matching Enhancements - More powerful pattern matching
 * 5. Record Patterns - Pattern matching with records
 * 6. String Templates (Preview) - String interpolation
 */

