import java.util.concurrent.*;

/**
 * Demonstrates Virtual Threads (Java 21+)
 * 
 * Virtual Threads: Lightweight threads managed by JVM
 * 
 * Features:
 * - Millions of threads possible
 * - Low memory footprint
 * - Managed by JVM, not OS
 * - Perfect for I/O-bound tasks
 */
public class VirtualThreads {
    
    public static void main(String[] args) throws Exception {
        System.out.println("=== Virtual Threads (Java 21+) ===\n");
        
        demonstrateCreatingVirtualThreads();
        demonstrateVirtualThreadPerTaskExecutor();
        demonstrateVirtualThreadCharacteristics();
        demonstrateWhenToUse();
    }
    
    private static void demonstrateCreatingVirtualThreads() {
        System.out.println("--- Creating Virtual Threads ---");
        
        // Method 1: Thread.ofVirtual()
        Thread virtualThread = Thread.ofVirtual()
            .name("virtual-thread-1")
            .start(() -> {
                System.out.println("Virtual thread: " + Thread.currentThread().getName());
                System.out.println("Is virtual: " + Thread.currentThread().isVirtual());
            });
        
        try {
            virtualThread.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        // Method 2: Thread.startVirtualThread()
        Thread.startVirtualThread(() -> {
            System.out.println("Started with startVirtualThread()");
        });
        
        System.out.println();
    }
    
    private static void demonstrateVirtualThreadPerTaskExecutor() throws Exception {
        System.out.println("--- Virtual Thread Per Task Executor ---");
        
        try (ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor()) {
            // Can create many virtual threads
            for (int i = 0; i < 1000; i++) {
                final int taskId = i;
                executor.submit(() -> {
                    try {
                        Thread.sleep(100); // Simulate I/O
                        System.out.println("Task " + taskId + " completed");
                    } catch (InterruptedException e) {
                        Thread.currentThread().interrupt();
                    }
                });
            }
            
            executor.shutdown();
            executor.awaitTermination(5, TimeUnit.SECONDS);
        }
        
        System.out.println("1000 tasks completed");
        System.out.println();
    }
    
    private static void demonstrateVirtualThreadCharacteristics() {
        System.out.println("--- Virtual Thread Characteristics ---");
        
        Thread virtualThread = Thread.ofVirtual().start(() -> {
            System.out.println("Thread name: " + Thread.currentThread().getName());
            System.out.println("Is virtual: " + Thread.currentThread().isVirtual());
            System.out.println("Thread group: " + Thread.currentThread().getThreadGroup().getName());
        });
        
        try {
            virtualThread.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    private static void demonstrateWhenToUse() {
        System.out.println("--- When to Use Virtual Threads ---");
        
        System.out.println("Use virtual threads for:");
        System.out.println("1. I/O-bound tasks (network, file I/O)");
        System.out.println("2. High concurrency (many concurrent tasks)");
        System.out.println("3. Blocking operations");
        System.out.println("4. Server applications");
        
        System.out.println("\nAvoid virtual threads for:");
        System.out.println("1. CPU-intensive tasks (use platform threads)");
        System.out.println("2. Tasks that pin threads");
        System.out.println("3. Native code that blocks");
        
        System.out.println("\nExample: Web server handling many requests");
        System.out.println("Virtual threads perfect for handling concurrent HTTP requests");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Virtual threads are lightweight (JVM-managed)
 * 2. Can create millions of virtual threads
 * 3. Low memory footprint (~few KB per thread)
 * 4. Perfect for I/O-bound tasks
 * 5. Created with Thread.ofVirtual() or Executors.newVirtualThreadPerTaskExecutor()
 * 6. Automatically scheduled on platform threads (carrier threads)
 * 7. Blocking doesn't block OS thread
 * 8. Better than thread pools for high concurrency
 * 9. Java 21+ feature
 * 10. Future of Java concurrency
 */

