import java.util.concurrent.atomic.*;

/**
 * Demonstrates Atomic Operations
 * 
 * Atomic classes provide thread-safe operations without locks
 * 
 * Note: Also covered in 01-keywords/AtomicClasses.java
 * This file focuses on synchronization aspects
 */
public class AtomicOperations {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Atomic Operations ===\n");
        
        demonstrateAtomicInteger();
        demonstrateCompareAndSet();
        demonstrateAtomicReference();
        demonstratePerformanceComparison();
    }
    
    private static void demonstrateAtomicInteger() throws InterruptedException {
        System.out.println("--- AtomicInteger ---");
        
        AtomicInteger counter = new AtomicInteger(0);
        
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    counter.incrementAndGet(); // Atomic operation
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final count: " + counter.get());
        System.out.println("Expected: 10000");
        
        System.out.println();
    }
    
    private static void demonstrateCompareAndSet() {
        System.out.println("--- Compare and Set (CAS) ---");
        
        AtomicInteger value = new AtomicInteger(10);
        
        // CAS: Compare current value, set if match
        boolean success1 = value.compareAndSet(10, 20);
        System.out.println("CAS(10, 20): " + success1 + ", value: " + value.get());
        
        boolean success2 = value.compareAndSet(10, 30); // Will fail
        System.out.println("CAS(10, 30): " + success2 + ", value: " + value.get());
        
        boolean success3 = value.compareAndSet(20, 30);
        System.out.println("CAS(20, 30): " + success3 + ", value: " + value.get());
        
        System.out.println();
    }
    
    private static void demonstrateAtomicReference() throws InterruptedException {
        System.out.println("--- AtomicReference ---");
        
        AtomicReference<String> message = new AtomicReference<>("Initial");
        
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                message.updateAndGet(current -> current + "-" + id);
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final message: " + message.get());
        
        System.out.println();
    }
    
    private static void demonstratePerformanceComparison() throws InterruptedException {
        System.out.println("--- Performance: Atomic vs Synchronized ---");
        
        // Atomic
        AtomicInteger atomicCounter = new AtomicInteger(0);
        long start = System.currentTimeMillis();
        Thread[] atomicThreads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            atomicThreads[i] = new Thread(() -> {
                for (int j = 0; j < 100000; j++) {
                    atomicCounter.incrementAndGet();
                }
            });
            atomicThreads[i].start();
        }
        for (Thread thread : atomicThreads) {
            thread.join();
        }
        long atomicTime = System.currentTimeMillis() - start;
        
        // Synchronized
        SynchronizedCounter syncCounter = new SynchronizedCounter();
        start = System.currentTimeMillis();
        Thread[] syncThreads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            syncThreads[i] = new Thread(() -> {
                for (int j = 0; j < 100000; j++) {
                    syncCounter.increment();
                }
            });
            syncThreads[i].start();
        }
        for (Thread thread : syncThreads) {
            thread.join();
        }
        long syncTime = System.currentTimeMillis() - start;
        
        System.out.println("Atomic time: " + atomicTime + "ms");
        System.out.println("Synchronized time: " + syncTime + "ms");
        System.out.println("Note: Atomic is often faster for single variable operations");
        
        System.out.println();
    }
}

class SynchronizedCounter {
    private int count = 0;
    
    public synchronized void increment() {
        count++;
    }
    
    public synchronized int getCount() {
        return count;
    }
}

/**
 * Key Points:
 * 
 * 1. Atomic classes provide lock-free thread-safe operations
 * 2. Use Compare-And-Swap (CAS) operations
 * 3. Better performance than synchronized for single variables
 * 4. AtomicInteger, AtomicLong, AtomicBoolean, AtomicReference
 * 5. Operations are atomic (all-or-nothing)
 * 6. No deadlocks (no locks)
 * 7. Good for counters and flags
 * 8. compareAndSet() for conditional updates
 * 9. updateAndGet() for functional updates
 * 10. Prefer over synchronized for single variable operations
 */

