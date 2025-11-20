/**
 * Demonstrates creating threads by extending Thread class
 * 
 * Method 1: Extend Thread class and override run() method
 * 
 * Pros:
 * - Simple and straightforward
 * - Direct access to Thread methods
 * 
 * Cons:
 * - Cannot extend another class (Java single inheritance)
 * - Less flexible than Runnable
 */
public class ThreadClass extends Thread {
    
    private String threadName;
    
    public ThreadClass(String threadName) {
        this.threadName = threadName;
    }
    
    @Override
    public void run() {
        for (int i = 0; i < 5; i++) {
            System.out.println(threadName + " - Count: " + i);
            try {
                Thread.sleep(500);
            } catch (InterruptedException e) {
                System.out.println(threadName + " interrupted");
                Thread.currentThread().interrupt();
                return;
            }
        }
        System.out.println(threadName + " finished");
    }
    
    public static void main(String[] args) {
        System.out.println("=== Thread Class Examples ===\n");
        
        // Create threads
        ThreadClass thread1 = new ThreadClass("Thread-1");
        ThreadClass thread2 = new ThreadClass("Thread-2");
        ThreadClass thread3 = new ThreadClass("Thread-3");
        
        // Start threads
        thread1.start();
        thread2.start();
        thread3.start();
        
        // Wait for threads to complete
        try {
            thread1.join();
            thread2.join();
            thread3.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println("\nAll threads completed");
    }
}

/**
 * Example: Thread with priority
 */
class PriorityThread extends Thread {
    private String name;
    
    public PriorityThread(String name, int priority) {
        this.name = name;
        setPriority(priority);
    }
    
    @Override
    public void run() {
        for (int i = 0; i < 5; i++) {
            System.out.println(name + " (Priority: " + getPriority() + ") - " + i);
        }
    }
    
    public static void main(String[] args) {
        PriorityThread high = new PriorityThread("High", Thread.MAX_PRIORITY);
        PriorityThread normal = new PriorityThread("Normal", Thread.NORM_PRIORITY);
        PriorityThread low = new PriorityThread("Low", Thread.MIN_PRIORITY);
        
        low.start();
        normal.start();
        high.start();
    }
}

/**
 * Key Points:
 * 
 * 1. Extend Thread class and override run() method
 * 2. Create instance and call start() (not run())
 * 3. start() creates new thread and calls run()
 * 4. run() executes in new thread
 * 5. join() waits for thread to complete
 * 6. Cannot extend another class (single inheritance limitation)
 * 7. Less flexible than Runnable interface
 * 8. Direct access to Thread methods (getName, getPriority, etc.)
 */

