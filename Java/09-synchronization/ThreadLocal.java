/**
 * Demonstrates ThreadLocal
 * 
 * ThreadLocal: Provides thread-local variables
 * 
 * Each thread has its own copy of the variable
 * 
 * Use cases:
 * - Per-thread state
 * - Avoiding synchronization
 * - Context passing
 */
public class ThreadLocal {
    
    // ThreadLocal variable
    private static final java.lang.ThreadLocal<Integer> threadLocal = 
        new java.lang.ThreadLocal<Integer>() {
            @Override
            protected Integer initialValue() {
                return 0; // Default value
            }
        };
    
    // ThreadLocal with initial value (Java 8+)
    private static final java.lang.ThreadLocal<String> threadLocalWithInitial = 
        java.lang.ThreadLocal.withInitial(() -> "Initial");
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== ThreadLocal Examples ===\n");
        
        demonstrateBasicThreadLocal();
        demonstrateThreadLocalWithInitial();
        demonstrateUserContext();
        demonstrateCleanup();
    }
    
    private static void demonstrateBasicThreadLocal() throws InterruptedException {
        System.out.println("--- Basic ThreadLocal ---");
        
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            final int threadId = i;
            threads[i] = new Thread(() -> {
                threadLocal.set(threadId * 10); // Set thread-local value
                System.out.println("Thread " + threadId + " value: " + threadLocal.get());
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateThreadLocalWithInitial() throws InterruptedException {
        System.out.println("--- ThreadLocal with Initial Value ---");
        
        Thread[] threads = new Thread[3];
        for (int i = 0; i < 3; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                System.out.println("Thread " + id + " initial: " + threadLocalWithInitial.get());
                threadLocalWithInitial.set("Modified-" + id);
                System.out.println("Thread " + id + " modified: " + threadLocalWithInitial.get());
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateUserContext() throws InterruptedException {
        System.out.println("--- User Context Example ---");
        
        UserContext.setUser("Alice");
        System.out.println("Main thread user: " + UserContext.getUser());
        
        Thread thread1 = new Thread(() -> {
            UserContext.setUser("Bob");
            System.out.println("Thread 1 user: " + UserContext.getUser());
        });
        
        Thread thread2 = new Thread(() -> {
            UserContext.setUser("Charlie");
            System.out.println("Thread 2 user: " + UserContext.getUser());
        });
        
        thread1.start();
        thread2.start();
        
        thread1.join();
        thread2.join();
        
        System.out.println("Main thread user (unchanged): " + UserContext.getUser());
        
        System.out.println();
    }
    
    private static void demonstrateCleanup() {
        System.out.println("--- ThreadLocal Cleanup ---");
        
        java.lang.ThreadLocal<String> local = new java.lang.ThreadLocal<>();
        local.set("Value");
        System.out.println("Value: " + local.get());
        
        local.remove(); // Clean up
        System.out.println("After remove: " + local.get());
        
        System.out.println("Note: Always remove ThreadLocal to avoid memory leaks");
        System.out.println();
    }
}

class UserContext {
    private static final java.lang.ThreadLocal<String> user = new java.lang.ThreadLocal<>();
    
    public static void setUser(String username) {
        user.set(username);
    }
    
    public static String getUser() {
        return user.get();
    }
    
    public static void clear() {
        user.remove();
    }
}

/**
 * Key Points:
 * 
 * 1. ThreadLocal provides thread-local variables
 * 2. Each thread has its own copy
 * 3. No synchronization needed
 * 4. Useful for per-thread state
 * 5. Can set initial value
 * 6. Must remove() to avoid memory leaks
 * 7. Good for context passing
 * 8. Avoid sharing mutable objects
 * 9. Not suitable for virtual threads (use Scoped Values)
 * 10. Clean up in finally block or use try-with-resources pattern
 * 
 * Memory Leak Warning:
 * - ThreadLocal values are stored in Thread
 * - If thread is long-lived, values persist
 * - Always call remove() when done
 * - Use InheritableThreadLocal for child threads
 */

