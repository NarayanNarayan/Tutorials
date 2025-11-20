/**
 * Demonstrates Synchronized Blocks
 * 
 * Synchronized blocks provide more fine-grained control than synchronized methods
 * 
 * Syntax: synchronized (lockObject) { ... }
 * 
 * Benefits:
 * - Can synchronize only part of method
 * - Can use different lock objects
 * - More flexible than synchronized methods
 */
public class SynchronizedBlocks {
    
    private int count = 0;
    private final Object lock = new Object();
    
    public void increment() {
        // Synchronized block
        synchronized (lock) {
            count++;
        }
    }
    
    public int getCount() {
        synchronized (lock) {
            return count;
        }
    }
    
    public void incrementWithThis() {
        // Synchronized block with 'this'
        synchronized (this) {
            count++;
        }
    }
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Synchronized Blocks ===\n");
        
        demonstrateSynchronizedBlock();
        demonstrateDifferentLocks();
        demonstrateFineGrainedControl();
    }
    
    private static void demonstrateSynchronizedBlock() throws InterruptedException {
        System.out.println("--- Basic Synchronized Block ---");
        
        SynchronizedBlocks obj = new SynchronizedBlocks();
        
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    obj.increment();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final count: " + obj.getCount());
        System.out.println("Expected: 10000");
        
        System.out.println();
    }
    
    private static void demonstrateDifferentLocks() {
        System.out.println("--- Different Lock Objects ---");
        
        SharedResource resource = new SharedResource();
        
        Thread t1 = new Thread(() -> {
            resource.method1();
        });
        
        Thread t2 = new Thread(() -> {
            resource.method2();
        });
        
        t1.start();
        t2.start();
        
        try {
            t1.join();
            t2.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    private static void demonstrateFineGrainedControl() {
        System.out.println("--- Fine-Grained Control ---");
        
        FineGrainedControl obj = new FineGrainedControl();
        
        Thread t1 = new Thread(() -> {
            obj.doWork();
        });
        
        Thread t2 = new Thread(() -> {
            obj.doWork();
        });
        
        t1.start();
        t2.start();
        
        try {
            t1.join();
            t2.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
}

class SharedResource {
    private final Object lock1 = new Object();
    private final Object lock2 = new Object();
    
    public void method1() {
        synchronized (lock1) {
            System.out.println("Method1 - Lock1 acquired");
            try {
                Thread.sleep(100);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }
    
    public void method2() {
        synchronized (lock2) {
            System.out.println("Method2 - Lock2 acquired");
            try {
                Thread.sleep(100);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }
}

class FineGrainedControl {
    private int count = 0;
    
    public void doWork() {
        // Non-critical section (not synchronized)
        System.out.println("Non-critical work");
        
        // Critical section (synchronized)
        synchronized (this) {
            count++;
            System.out.println("Critical section - count: " + count);
        }
        
        // Non-critical section (not synchronized)
        System.out.println("More non-critical work");
    }
}

/**
 * Key Points:
 * 
 * 1. synchronized (lockObject) { ... }
 * 2. More flexible than synchronized methods
 * 3. Can synchronize only part of method
 * 4. Can use different lock objects
 * 5. synchronized (this) uses object lock
 * 6. synchronized (ClassName.class) uses class lock
 * 7. Better performance (smaller critical section)
 * 8. More control over what gets synchronized
 * 9. Can use custom lock objects
 * 10. Prefer over synchronized methods for flexibility
 */

