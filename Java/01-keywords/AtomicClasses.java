import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;
import java.util.concurrent.atomic.AtomicIntegerArray;
import java.util.concurrent.atomic.LongAdder;
import java.util.concurrent.atomic.DoubleAdder;

/**
 * Demonstrates Atomic Classes in Java
 * 
 * Atomic classes provide:
 * 1. Thread-safe operations without explicit synchronization
 * 2. Compare-and-Swap (CAS) operations
 * 3. Better performance than synchronized blocks for single variable operations
 * 
 * Available atomic classes:
 * - AtomicInteger, AtomicLong, AtomicBoolean
 * - AtomicReference<T>
 * - AtomicIntegerArray, AtomicLongArray
 * - LongAdder, DoubleAdder (for high-contention scenarios)
 */
public class AtomicClasses {
    
    public static void main(String[] args) throws InterruptedException {
        System.out.println("=== Atomic Classes Examples ===\n");
        
        demonstrateAtomicInteger();
        demonstrateAtomicLong();
        demonstrateAtomicBoolean();
        demonstrateAtomicReference();
        demonstrateAtomicIntegerArray();
        demonstrateLongAdder();
        demonstrateCompareAndSet();
    }
    
    /**
     * AtomicInteger - thread-safe integer operations
     */
    private static void demonstrateAtomicInteger() throws InterruptedException {
        System.out.println("--- AtomicInteger Example ---");
        
        AtomicInteger counter = new AtomicInteger(0);
        
        // Create multiple threads incrementing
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
        
        System.out.println("Final counter value: " + counter.get());
        System.out.println("Expected: 10000\n");
    }
    
    /**
     * AtomicLong - thread-safe long operations
     */
    private static void demonstrateAtomicLong() {
        System.out.println("--- AtomicLong Example ---");
        
        AtomicLong timestamp = new AtomicLong(System.currentTimeMillis());
        
        // Update operations
        long oldValue = timestamp.getAndSet(System.currentTimeMillis());
        System.out.println("Old timestamp: " + oldValue);
        System.out.println("New timestamp: " + timestamp.get());
        
        // Add operations
        long added = timestamp.addAndGet(1000);
        System.out.println("After adding 1000: " + added);
        
        System.out.println();
    }
    
    /**
     * AtomicBoolean - thread-safe boolean flag
     */
    private static void demonstrateAtomicBoolean() {
        System.out.println("--- AtomicBoolean Example ---");
        
        AtomicBoolean flag = new AtomicBoolean(false);
        
        // Compare and set
        boolean set = flag.compareAndSet(false, true);
        System.out.println("Set flag to true: " + set);
        System.out.println("Flag value: " + flag.get());
        
        // Try to set again (will fail because current value is true, not false)
        boolean setAgain = flag.compareAndSet(false, true);
        System.out.println("Try to set again: " + setAgain);
        System.out.println("Flag value: " + flag.get());
        
        System.out.println();
    }
    
    /**
     * AtomicReference - thread-safe reference to an object
     */
    private static void demonstrateAtomicReference() {
        System.out.println("--- AtomicReference Example ---");
        
        AtomicReference<String> message = new AtomicReference<>("Hello");
        
        // Get and set
        String oldMessage = message.getAndSet("World");
        System.out.println("Old message: " + oldMessage);
        System.out.println("New message: " + message.get());
        
        // Update with function
        message.updateAndGet(msg -> msg + "!");
        System.out.println("Updated message: " + message.get());
        
        // Custom class example
        AtomicReference<Person> personRef = new AtomicReference<>(new Person("Alice", 25));
        personRef.updateAndGet(p -> new Person(p.getName(), p.getAge() + 1));
        System.out.println("Updated person: " + personRef.get());
        
        System.out.println();
    }
    
    /**
     * AtomicIntegerArray - thread-safe array operations
     */
    private static void demonstrateAtomicIntegerArray() {
        System.out.println("--- AtomicIntegerArray Example ---");
        
        AtomicIntegerArray array = new AtomicIntegerArray(5);
        
        // Set values
        for (int i = 0; i < array.length(); i++) {
            array.set(i, i * 10);
        }
        
        // Get and add
        int oldValue = array.getAndAdd(2, 5);
        System.out.println("Old value at index 2: " + oldValue);
        System.out.println("New value at index 2: " + array.get(2));
        
        // Compare and set
        boolean updated = array.compareAndSet(3, 30, 35);
        System.out.println("Updated index 3: " + updated);
        System.out.println("Value at index 3: " + array.get(3));
        
        System.out.println();
    }
    
    /**
     * LongAdder - optimized for high-contention scenarios
     */
    private static void demonstrateLongAdder() throws InterruptedException {
        System.out.println("--- LongAdder Example (High Contention) ---");
        
        LongAdder adder = new LongAdder();
        
        // Multiple threads adding values
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            final int value = i;
            threads[i] = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    adder.add(value);
                }
            });
            threads[i].start();
        }
        
        for (Thread thread : threads) {
            thread.join();
        }
        
        System.out.println("Final sum: " + adder.sum());
        System.out.println("Reset adder");
        adder.reset();
        System.out.println("After reset: " + adder.sum());
        
        System.out.println();
    }
    
    /**
     * Compare and Set operations - fundamental CAS operation
     */
    private static void demonstrateCompareAndSet() {
        System.out.println("--- Compare and Set Operations ---");
        
        AtomicInteger value = new AtomicInteger(10);
        
        // CAS: Compare current value with expected, set if match
        boolean success1 = value.compareAndSet(10, 20);
        System.out.println("CAS(10, 20): " + success1 + ", value: " + value.get());
        
        boolean success2 = value.compareAndSet(10, 30); // Will fail, current is 20
        System.out.println("CAS(10, 30): " + success2 + ", value: " + value.get());
        
        boolean success3 = value.compareAndSet(20, 30);
        System.out.println("CAS(20, 30): " + success3 + ", value: " + value.get());
        
        // Weak compare and set (may fail spuriously)
        boolean weakSuccess = value.weakCompareAndSet(30, 40);
        System.out.println("Weak CAS(30, 40): " + weakSuccess + ", value: " + value.get());
        
        System.out.println();
    }
}

/**
 * Example class for AtomicReference demonstration
 */
class Person {
    private String name;
    private int age;
    
    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }
    
    public String getName() {
        return name;
    }
    
    public int getAge() {
        return age;
    }
    
    @Override
    public String toString() {
        return name + " (" + age + ")";
    }
}

/**
 * Performance comparison example
 */
class AtomicVsSynchronized {
    private AtomicInteger atomicCounter = new AtomicInteger(0);
    private int synchronizedCounter = 0;
    
    // Atomic operation - usually faster
    public void incrementAtomic() {
        atomicCounter.incrementAndGet();
    }
    
    // Synchronized operation - may be slower due to locking
    public synchronized void incrementSynchronized() {
        synchronizedCounter++;
    }
    
    public int getAtomicValue() {
        return atomicCounter.get();
    }
    
    public int getSynchronizedValue() {
        return synchronizedCounter;
    }
}

/**
 * Common atomic operations:
 * 
 * get() - get current value
 * set(newValue) - set value
 * getAndSet(newValue) - get old value and set new
 * compareAndSet(expected, update) - CAS operation
 * incrementAndGet() - increment and return new value
 * getAndIncrement() - get old value and increment
 * addAndGet(delta) - add and return new value
 * getAndAdd(delta) - get old value and add
 * updateAndGet(function) - update with function
 * accumulateAndGet(value, function) - accumulate with function
 */

