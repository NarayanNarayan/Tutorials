/**
 * Demonstrates creating threads by implementing Runnable interface
 * 
 * Method 2: Implement Runnable interface
 * 
 * Pros:
 * - More flexible (can extend other classes)
 * - Recommended approach
 * - Can be used with ExecutorService
 * 
 * Cons:
 * - Slightly more verbose
 */
public class RunnableInterface implements Runnable {
    
    private String threadName;
    
    public RunnableInterface(String threadName) {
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
        System.out.println("=== Runnable Interface Examples ===\n");
        
        // Method 1: Create class implementing Runnable
        RunnableInterface task1 = new RunnableInterface("Task-1");
        Thread thread1 = new Thread(task1);
        thread1.start();
        
        // Method 2: Anonymous inner class
        Thread thread2 = new Thread(new Runnable() {
            @Override
            public void run() {
                System.out.println("Anonymous Runnable running");
            }
        });
        thread2.start();
        
        // Method 3: Lambda expression (Java 8+)
        Thread thread3 = new Thread(() -> {
            System.out.println("Lambda Runnable running");
        });
        thread3.start();
        
        // Method 4: Method reference
        Thread thread4 = new Thread(RunnableInterface::staticMethod);
        thread4.start();
        
        // Wait for threads
        try {
            thread1.join();
            thread2.join();
            thread3.join();
            thread4.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println("\nAll threads completed");
    }
    
    public static void staticMethod() {
        System.out.println("Static method running in thread");
    }
}

/**
 * Example: Runnable with multiple threads
 */
class MultiThreadExample {
    public static void main(String[] args) {
        // Create multiple threads with same Runnable
        Runnable task = () -> {
            String threadName = Thread.currentThread().getName();
            for (int i = 0; i < 3; i++) {
                System.out.println(threadName + " - " + i);
                try {
                    Thread.sleep(100);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    return;
                }
            }
        };
        
        Thread t1 = new Thread(task, "Worker-1");
        Thread t2 = new Thread(task, "Worker-2");
        Thread t3 = new Thread(task, "Worker-3");
        
        t1.start();
        t2.start();
        t3.start();
        
        try {
            t1.join();
            t2.join();
            t3.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}

/**
 * Key Points:
 * 
 * 1. Implement Runnable interface
 * 2. Override run() method
 * 3. Pass Runnable to Thread constructor
 * 4. Call start() on Thread instance
 * 5. More flexible than extending Thread
 * 6. Can extend other classes
 * 7. Can use lambda expressions
 * 8. Recommended approach
 * 9. Can be used with ExecutorService
 * 10. Better separation of concerns
 */

