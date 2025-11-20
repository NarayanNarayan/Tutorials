/**
 * Demonstrates the 'volatile' keyword in Java
 * 
 * volatile ensures:
 * 1. Visibility: Changes to volatile variables are immediately visible to all threads
 * 2. Prevents compiler optimizations that might cache the value
 * 3. Happens-before relationship for reads/writes
 * 
 * Use volatile for:
 * - Simple flags (boolean)
 * - Single variable shared between threads
 * - When you need visibility guarantees but not atomicity
 */
public class VolatileKeyword {
    
    // Without volatile - may not be visible to other threads
    private boolean flag = false;
    
    // With volatile - guaranteed visibility across threads
    private volatile boolean volatileFlag = false;
    
    // Volatile counter - visible but NOT atomic
    private volatile int volatileCounter = 0;
    
    // Regular counter for comparison
    private int regularCounter = 0;
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Volatile Keyword Examples ===\n");
        
        demonstrateVisibility();
        demonstrateNonAtomicity();
    }
    
    /**
     * Demonstrates visibility guarantee of volatile
     */
    private static void demonstrateVisibility() throws InterruptedException {
        System.out.println("--- Visibility Example ---");
        
        SharedData data = new SharedData();
        
        // Thread that reads the flag
        Thread readerThread = new Thread(() -> {
            while (!data.isRunning()) {
                // Busy wait - without volatile, this might loop forever
                // because the thread might cache the value
            }
            System.out.println("Reader thread detected flag change!");
        });
        
        // Thread that sets the flag
        Thread writerThread = new Thread(() -> {
            try {
                Thread.sleep(1000); // Wait 1 second
                System.out.println("Writer thread setting flag to true");
                data.setRunning(true);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });
        
        readerThread.start();
        writerThread.start();
        
        readerThread.join();
        writerThread.join();
        
        System.out.println();
    }
    
    /**
     * Demonstrates that volatile provides visibility but NOT atomicity
     * For compound operations, you still need synchronization
     */
    private static void demonstrateNonAtomicity() throws InterruptedException {
        System.out.println("--- Non-Atomicity Example ---");
        System.out.println("Volatile ensures visibility but NOT atomicity for compound operations\n");
        
        Counter counter = new Counter();
        
        // Create multiple threads incrementing the counter
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    counter.incrementVolatile(); // Not atomic!
                    counter.incrementSynchronized(); // Atomic
                }
            });
            threads[i].start();
        }
        
        // Wait for all threads to complete
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Volatile counter (expected 10000, but may be less): " + 
                         counter.getVolatileCounter());
        System.out.println("Synchronized counter (expected 10000): " + 
                         counter.getSynchronizedCounter());
        System.out.println("\nNote: Volatile counter may show less than 10000 due to race conditions");
        System.out.println("Volatile ensures visibility but not atomicity for read-modify-write operations");
    }
}

/**
 * Example class demonstrating volatile for visibility
 */
class SharedData {
    // Volatile ensures this change is visible to all threads
    private volatile boolean running = false;
    
    public boolean isRunning() {
        return running;
    }
    
    public void setRunning(boolean running) {
        this.running = running;
    }
}

/**
 * Example showing volatile doesn't provide atomicity
 */
class Counter {
    private volatile int volatileCounter = 0;
    private int synchronizedCounter = 0;
    
    // This is NOT atomic - read, modify, write are separate operations
    public void incrementVolatile() {
        volatileCounter++; // Not thread-safe despite volatile!
    }
    
    // This IS atomic - synchronized ensures atomicity
    public synchronized void incrementSynchronized() {
        synchronizedCounter++;
    }
    
    public int getVolatileCounter() {
        return volatileCounter;
    }
    
    public int getSynchronizedCounter() {
        return synchronizedCounter;
    }
}

/**
 * When to use volatile:
 * 
 * GOOD uses:
 * - Simple flags: volatile boolean shutdown = false;
 * - Single writer, multiple readers
 * - Variables that are written once and read many times
 * 
 * BAD uses (need synchronization instead):
 * - Compound operations: counter++ (read-modify-write)
 * - Multiple writers
 * - Complex state updates
 */
class VolatileBestPractices {
    // Good: Simple flag
    private volatile boolean isShutdown = false;
    
    // Good: Configuration that's set once
    private volatile String configValue;
    
    // Bad: Counter (needs atomic class or synchronization)
    // private volatile int count = 0; // WRONG for increment operations
    
    public void shutdown() {
        isShutdown = true; // Single write - volatile is perfect
    }
    
    public boolean isShutdown() {
        return isShutdown; // Multiple reads - volatile ensures visibility
    }
}

