import java.util.concurrent.Semaphore;

/**
 * Demonstrates Semaphore
 * 
 * Semaphore: Controls access to a resource with a permit system
 * 
 * Use cases:
 * - Limit number of concurrent accesses
 * - Resource pooling
 * - Rate limiting
 */
public class Semaphores {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Semaphore Examples ===\n");
        
        demonstrateBasicSemaphore();
        demonstrateResourcePooling();
        demonstrateBinarySemaphore();
    }
    
    private static void demonstrateBasicSemaphore() throws InterruptedException {
        System.out.println("--- Basic Semaphore ---");
        
        // Semaphore with 3 permits
        Semaphore semaphore = new Semaphore(3);
        
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    semaphore.acquire(); // Acquire permit
                    System.out.println("Thread " + id + " acquired permit");
                    Thread.sleep(1000);
                    System.out.println("Thread " + id + " releasing permit");
                    semaphore.release(); // Release permit
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateResourcePooling() throws InterruptedException {
        System.out.println("--- Resource Pooling ---");
        
        ResourcePool pool = new ResourcePool(2); // Pool of 2 resources
        
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    String resource = pool.acquireResource();
                    System.out.println("Thread " + id + " using: " + resource);
                    Thread.sleep(1000);
                    pool.releaseResource(resource);
                    System.out.println("Thread " + id + " released: " + resource);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println();
    }
    
    private static void demonstrateBinarySemaphore() {
        System.out.println("--- Binary Semaphore (Mutex) ---");
        
        // Binary semaphore (1 permit) acts like a mutex
        Semaphore mutex = new Semaphore(1);
        
        SharedCounter counter = new SharedCounter(mutex);
        
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 100; j++) {
                    counter.increment();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            try {
                thread.join();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
        
        System.out.println("Final count: " + counter.getCount());
        
        System.out.println();
    }
}

class ResourcePool {
    private final Semaphore semaphore;
    private final String[] resources;
    private final boolean[] inUse;
    
    public ResourcePool(int size) {
        this.semaphore = new Semaphore(size);
        this.resources = new String[size];
        this.inUse = new boolean[size];
        
        for (int i = 0; i < size; i++) {
            resources[i] = "Resource-" + i;
            inUse[i] = false;
        }
    }
    
    public String acquireResource() throws InterruptedException {
        semaphore.acquire();
        synchronized (this) {
            for (int i = 0; i < resources.length; i++) {
                if (!inUse[i]) {
                    inUse[i] = true;
                    return resources[i];
                }
            }
        }
        return null;
    }
    
    public synchronized void releaseResource(String resource) {
        for (int i = 0; i < resources.length; i++) {
            if (resources[i].equals(resource)) {
                inUse[i] = false;
                semaphore.release();
                break;
            }
        }
    }
}

class SharedCounter {
    private int count = 0;
    private final Semaphore mutex;
    
    public SharedCounter(Semaphore mutex) {
        this.mutex = mutex;
    }
    
    public void increment() {
        try {
            mutex.acquire();
            count++;
            mutex.release();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    public int getCount() {
        return count;
    }
}

/**
 * Key Points:
 * 
 * 1. Semaphore controls access with permits
 * 2. acquire() - get permit (blocks if none available)
 * 3. release() - return permit
 * 4. tryAcquire() - non-blocking acquisition
 * 5. Useful for resource pooling
 * 6. Can limit concurrent accesses
 * 7. Binary semaphore (1 permit) acts as mutex
 * 8. Fair semaphore for FIFO ordering
 * 9. More flexible than synchronized
 * 10. Good for rate limiting
 */

