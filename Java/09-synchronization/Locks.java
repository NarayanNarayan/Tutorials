import java.util.concurrent.locks.*;

/**
 * Demonstrates Locks (ReentrantLock, ReadWriteLock)
 * 
 * Locks provide more flexibility than synchronized keyword
 * 
 * Features:
 * - ReentrantLock: Similar to synchronized but more flexible
 * - ReadWriteLock: Separate read and write locks
 * - Try lock: Non-blocking lock acquisition
 * - Fair locks: FIFO ordering
 */
public class Locks {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Locks Examples ===\n");
        
        demonstrateReentrantLock();
        demonstrateReadWriteLock();
        demonstrateTryLock();
        demonstrateFairLock();
    }
    
    private static void demonstrateReentrantLock() throws InterruptedException {
        System.out.println("--- ReentrantLock ---");
        
        CounterWithLock counter = new CounterWithLock();
        
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    counter.increment();
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final count: " + counter.getCount());
        System.out.println("Expected: 10000");
        
        System.out.println();
    }
    
    private static void demonstrateReadWriteLock() throws InterruptedException {
        System.out.println("--- ReadWriteLock ---");
        
        SharedData data = new SharedData();
        
        // Multiple readers
        Thread[] readers = new Thread[5];
        for (int i = 0; i < 5; i++) {
            readers[i] = new Thread(() -> {
                for (int j = 0; j < 10; j++) {
                    data.read();
                }
            });
            readers[i].start();
        }
        
        // Single writer
        Thread writer = new Thread(() -> {
            for (int j = 0; j < 5; j++) {
                data.write(j);
            }
        });
        writer.start();
        
        for (Thread reader : readers) {
            reader.join();
        }
        writer.join();
        
        System.out.println();
    }
    
    private static void demonstrateTryLock() {
        System.out.println("--- Try Lock (Non-blocking) ---");
        
        ReentrantLock lock = new ReentrantLock();
        
        // Try to acquire lock
        if (lock.tryLock()) {
            try {
                System.out.println("Lock acquired");
                Thread.sleep(100);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            } finally {
                lock.unlock();
            }
        } else {
            System.out.println("Could not acquire lock");
        }
        
        System.out.println();
    }
    
    private static void demonstrateFairLock() {
        System.out.println("--- Fair Lock ---");
        
        // Fair lock (FIFO ordering)
        ReentrantLock fairLock = new ReentrantLock(true);
        
        Thread[] threads = new Thread[5];
        for (int i = 0; i < 5; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                fairLock.lock();
                try {
                    System.out.println("Thread " + id + " acquired lock");
                } finally {
                    fairLock.unlock();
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
        
        System.out.println();
    }
}

class CounterWithLock {
    private int count = 0;
    private final ReentrantLock lock = new ReentrantLock();
    
    public void increment() {
        lock.lock();
        try {
            count++;
        } finally {
            lock.unlock(); // Always unlock in finally
        }
    }
    
    public int getCount() {
        lock.lock();
        try {
            return count;
        } finally {
            lock.unlock();
        }
    }
}

class SharedData {
    private int data = 0;
    private final ReadWriteLock lock = new ReentrantReadWriteLock();
    private final Lock readLock = lock.readLock();
    private final Lock writeLock = lock.writeLock();
    
    public void read() {
        readLock.lock();
        try {
            System.out.println("Read: " + data);
            Thread.sleep(10);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            readLock.unlock();
        }
    }
    
    public void write(int value) {
        writeLock.lock();
        try {
            data = value;
            System.out.println("Write: " + data);
            Thread.sleep(10);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            writeLock.unlock();
        }
    }
}

/**
 * Key Points:
 * 
 * 1. ReentrantLock: More flexible than synchronized
 * 2. Must unlock in finally block
 * 3. ReadWriteLock: Separate read/write locks
 * 4. Multiple readers can read simultaneously
 * 5. Only one writer at a time
 * 6. tryLock(): Non-blocking lock acquisition
 * 7. Fair locks: FIFO ordering
 * 8. More control than synchronized
 * 9. Can interrupt lock acquisition
 * 10. Better for complex locking scenarios
 */

