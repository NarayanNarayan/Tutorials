/**
 * Demonstrates other special keywords in Java
 * 
 * Covers:
 * 1. transient - Excludes fields from serialization
 * 2. native - Methods implemented in native code (JNI)
 * 3. synchronized - Method/block synchronization
 * 4. strictfp - Strict floating-point precision
 * 5. assert - Assertions for debugging
 */
import java.io.*;

public class OtherKeywords {
    
    public static void main(String[] args) {
        System.out.println("=== Other Special Keywords ===\n");
        
        demonstrateTransient();
        demonstrateSynchronized();
        demonstrateStrictfp();
        demonstrateAssert();
        demonstrateNative();
    }
    
    /**
     * transient - Fields marked as transient are not serialized
     */
    private static void demonstrateTransient() {
        System.out.println("--- transient Keyword ---");
        
        User user = new User("John Doe", "password123", 30);
        System.out.println("Before serialization:");
        System.out.println(user);
        
        // Serialize
        try (ObjectOutputStream oos = new ObjectOutputStream(
                new FileOutputStream("user.ser"))) {
            oos.writeObject(user);
            System.out.println("User serialized successfully");
        } catch (IOException e) {
            e.printStackTrace();
        }
        
        // Deserialize
        try (ObjectInputStream ois = new ObjectInputStream(
                new FileInputStream("user.ser"))) {
            User deserializedUser = (User) ois.readObject();
            System.out.println("After deserialization:");
            System.out.println(deserializedUser);
            System.out.println("Note: password is null (transient field not serialized)");
        } catch (IOException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        
        // Clean up
        new File("user.ser").delete();
        System.out.println();
    }
    
    /**
     * synchronized - Ensures only one thread can execute at a time
     */
    private static void demonstrateSynchronized() {
        System.out.println("--- synchronized Keyword ---");
        
        SharedResource resource = new SharedResource();
        
        // Multiple threads accessing shared resource
        Thread t1 = new Thread(() -> {
            for (int i = 0; i < 5; i++) {
                resource.synchronizedMethod("Thread-1");
            }
        });
        
        Thread t2 = new Thread(() -> {
            for (int i = 0; i < 5; i++) {
                resource.synchronizedMethod("Thread-2");
            }
        });
        
        t1.start();
        t2.start();
        
        try {
            t1.join();
            t2.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        // Synchronized block example
        System.out.println("\nSynchronized block example:");
        Thread t3 = new Thread(() -> {
            synchronized (resource) {
                for (int i = 0; i < 3; i++) {
                    System.out.println("Thread-3 in synchronized block: " + i);
                }
            }
        });
        
        Thread t4 = new Thread(() -> {
            synchronized (resource) {
                for (int i = 0; i < 3; i++) {
                    System.out.println("Thread-4 in synchronized block: " + i);
                }
            }
        });
        
        t3.start();
        t4.start();
        
        try {
            t3.join();
            t4.join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
    
    /**
     * strictfp - Ensures consistent floating-point calculations across platforms
     */
    private static void demonstrateStrictfp() {
        System.out.println("--- strictfp Keyword ---");
        
        StrictfpCalculator calc = new StrictfpCalculator();
        double result = calc.calculate(10.5, 3.2);
        System.out.println("Strictfp calculation result: " + result);
        System.out.println("Note: strictfp ensures IEEE 754 compliance across platforms");
        System.out.println();
    }
    
    /**
     * assert - Assertions for debugging (disabled by default in production)
     */
    private static void demonstrateAssert() {
        System.out.println("--- assert Keyword ---");
        System.out.println("Run with -ea flag to enable assertions: java -ea OtherKeywords");
        
        int value = 10;
        
        // Simple assertion
        assert value > 0 : "Value must be positive";
        System.out.println("Assertion passed: value is positive");
        
        // Assertion with message
        assert value < 100 : "Value " + value + " is too large";
        System.out.println("Assertion passed: value is within range");
        
        // This would throw AssertionError if assertions are enabled
        // assert value < 5 : "This will fail";
        
        System.out.println("Note: Assertions are disabled by default");
        System.out.println("Enable with: java -ea ClassName");
        System.out.println();
    }
    
    /**
     * native - Methods implemented in native code (C/C++)
     * Note: Actual native implementation not shown here
     */
    private static void demonstrateNative() {
        System.out.println("--- native Keyword ---");
        System.out.println("Native methods are declared in Java but implemented in native code");
        System.out.println("Example declaration:");
        System.out.println("  public native void nativeMethod();");
        System.out.println("  public native int calculate(int a, int b);");
        System.out.println();
        System.out.println("Native methods require:");
        System.out.println("1. JNI (Java Native Interface)");
        System.out.println("2. Native library (.dll, .so, .dylib)");
        System.out.println("3. System.loadLibrary() call");
        System.out.println();
    }
}

/**
 * Example class demonstrating transient keyword
 */
class User implements Serializable {
    private String username;
    private transient String password; // Won't be serialized
    private int age;
    
    public User(String username, String password, int age) {
        this.username = username;
        this.password = password;
        this.age = age;
    }
    
    @Override
    public String toString() {
        return "User{username='" + username + "', password='" + 
               (password != null ? password : "null") + "', age=" + age + "}";
    }
}

/**
 * Example class demonstrating synchronized keyword
 */
class SharedResource {
    private int counter = 0;
    
    // Synchronized method - only one thread can execute at a time
    public synchronized void synchronizedMethod(String threadName) {
        counter++;
        System.out.println(threadName + " - Counter: " + counter);
        try {
            Thread.sleep(100); // Simulate work
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    // Non-synchronized method
    public void nonSynchronizedMethod(String threadName) {
        counter++; // Not thread-safe!
        System.out.println(threadName + " - Counter: " + counter);
    }
    
    // Synchronized block with object lock
    public void synchronizedBlock() {
        synchronized (this) {
            // Critical section
            counter++;
        }
    }
    
    // Synchronized block with class lock
    public static void synchronizedStaticBlock() {
        synchronized (SharedResource.class) {
            // Static synchronized block
        }
    }
}

/**
 * Example class demonstrating strictfp keyword
 */
strictfp class StrictfpCalculator {
    // All methods in strictfp class are implicitly strictfp
    public double calculate(double a, double b) {
        return a * b / 3.14159;
    }
    
    // Explicit strictfp method
    public strictfp double preciseCalculation(double x, double y) {
        return Math.sqrt(x * x + y * y);
    }
}

/**
 * Summary of keywords:
 * 
 * transient:
 * - Excludes field from serialization
 * - Useful for sensitive data (passwords, keys)
 * - Useful for non-serializable objects
 * 
 * native:
 * - Method implemented in native code (C/C++)
 * - Requires JNI
 * - Used for system-level operations
 * 
 * synchronized:
 * - Ensures thread-safe access
 * - Can be used on methods or blocks
 * - Provides mutual exclusion
 * 
 * strictfp:
 * - Ensures IEEE 754 floating-point compliance
 * - Makes calculations consistent across platforms
 * - Can be applied to class or method
 * 
 * assert:
 * - Used for debugging and testing
 * - Disabled by default
 * - Enable with -ea JVM flag
 * - Should not be used for input validation
 */

