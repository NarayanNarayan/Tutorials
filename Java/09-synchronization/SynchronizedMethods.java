/**
 * Demonstrates Synchronized Methods
 * 
 * Synchronized methods ensure only one thread can execute the method at a time
 * 
 * Syntax: synchronized methodName() { ... }
 * 
 * Uses: Intrinsic lock (monitor) of the object
 */
public class SynchronizedMethods {
    
    private int count = 0;
    
    // Synchronized method
    public synchronized void increment() {
        count++;
    }
    
    // Synchronized method
    public synchronized int getCount() {
        return count;
    }
    
    // Non-synchronized method (not thread-safe)
    public void unsafeIncrement() {
        count++;
    }
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Synchronized Methods ===\n");
        
        demonstrateSynchronizedMethod();
        demonstrateStaticSynchronized();
    }
    
    private static void demonstrateSynchronizedMethod() throws InterruptedException {
        System.out.println("--- Synchronized Instance Method ---");
        
        SynchronizedMethods obj = new SynchronizedMethods();
        
        // Create multiple threads
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    obj.increment(); // Thread-safe
                }
            });
            threads[i].start();
        }
        
        // Wait for all threads
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final count (synchronized): " + obj.getCount());
        System.out.println("Expected: 10000");
        
        // Compare with unsafe
        SynchronizedMethods unsafe = new SynchronizedMethods();
        Thread[] unsafeThreads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            unsafeThreads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    unsafe.unsafeIncrement(); // Not thread-safe
                }
            });
            unsafeThreads[i].start();
        }
        
        for (Thread thread : unsafeThreads) {
            thread.join();
        }
        
        System.out.println("Final count (unsafe): " + unsafe.getCount());
        System.out.println("May be less than 10000 due to race conditions");
        
        System.out.println();
    }
    
    private static void demonstrateStaticSynchronized() throws InterruptedException {
        System.out.println("--- Static Synchronized Method ---");
        
        // Static synchronized uses class lock
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            threads[i] = new Thread(() -> {
                Counter.increment();
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Static counter: " + Counter.getCount());
        
        System.out.println();
    }
}

class Counter {
    private static int count = 0;
    
    // Static synchronized method
    public static synchronized void increment() {
        count++;
    }
    
    public static synchronized int getCount() {
        return count;
    }
}

/**
 * Key Points:
 * 
 * 1. synchronized keyword on method
 * 2. Uses intrinsic lock (monitor) of object
 * 3. Only one thread can execute synchronized method at a time
 * 4. Static synchronized uses class lock
 * 5. Instance synchronized uses object lock
 * 6. Simple but less flexible than explicit locks
 * 7. Can cause deadlocks if not careful
 * 8. All synchronized methods of same object share same lock
 * 9. Thread-safe but may have performance impact
 * 10. Good for simple synchronization needs
 */

