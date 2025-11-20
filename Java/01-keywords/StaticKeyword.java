/**
 * Demonstrates the 'static' keyword in Java
 * 
 * static can be used with:
 * 1. Variables - class-level variables shared by all instances
 * 2. Methods - can be called without creating an object
 * 3. Blocks - executed when class is loaded
 * 4. Nested classes - inner class that doesn't need outer class instance
 */
public class StaticKeyword {
    
    // Instance variable - each object has its own copy
    private int instanceVariable = 0;
    
    // Static variable - shared by all instances
    private static int staticVariable = 0;
    
    // Static constant
    public static final String COMPANY_NAME = "Java Corp";
    
    // Static block - executed when class is first loaded
    static {
        System.out.println("Static block executed - class is being loaded");
        staticVariable = 100;
    }
    
    // Instance block - executed before constructor
    {
        System.out.println("Instance block executed");
        instanceVariable = 10;
    }
    
    public StaticKeyword() {
        System.out.println("Constructor executed");
    }
    
    // Instance method - requires object to call
    public void instanceMethod() {
        instanceVariable++;
        staticVariable++; // Can access static from instance method
        System.out.println("Instance variable: " + instanceVariable);
        System.out.println("Static variable: " + staticVariable);
    }
    
    // Static method - can be called without object
    public static void staticMethod() {
        // instanceVariable++; // ERROR: Cannot access instance variable from static method
        staticVariable++;
        System.out.println("Static method called. Static variable: " + staticVariable);
    }
    
    // Static method accessing instance variable through parameter
    public static void staticMethodWithObject(StaticKeyword obj) {
        obj.instanceVariable++;
        System.out.println("Accessed instance variable through parameter: " + obj.instanceVariable);
    }
    
    public static void main(String[] args) {
        System.out.println("=== Static Keyword Examples ===\n");
        
        // Accessing static variable and method without creating object
        System.out.println("Static variable: " + staticVariable);
        System.out.println("Static constant: " + COMPANY_NAME);
        staticMethod();
        
        System.out.println("\n--- Creating first object ---");
        StaticKeyword obj1 = new StaticKeyword();
        obj1.instanceMethod();
        
        System.out.println("\n--- Creating second object ---");
        StaticKeyword obj2 = new StaticKeyword();
        obj2.instanceMethod();
        
        // Notice static variable is shared
        System.out.println("\nStatic variable after both objects: " + staticVariable);
        
        // Static nested class example
        StaticNestedClass nested = new StaticNestedClass();
        nested.display();
        
        // Static import example (shown in comments)
        // import static java.lang.Math.PI;
        // import static java.lang.Math.pow;
        // Then you can use: double area = PI * pow(radius, 2);
    }
    
    // Static nested class
    static class StaticNestedClass {
        private static int nestedStaticVar = 50;
        
        public void display() {
            System.out.println("Static nested class");
            System.out.println("Nested static variable: " + nestedStaticVar);
            // Can access outer class static members
            System.out.println("Outer static variable: " + staticVariable);
        }
    }
}

// Example demonstrating static vs instance
class Counter {
    private static int staticCount = 0;
    private int instanceCount = 0;
    
    public void increment() {
        staticCount++;
        instanceCount++;
    }
    
    public void display() {
        System.out.println("Static count: " + staticCount + ", Instance count: " + instanceCount);
    }
    
    public static void main(String[] args) {
        Counter c1 = new Counter();
        Counter c2 = new Counter();
        Counter c3 = new Counter();
        
        c1.increment();
        c2.increment();
        c3.increment();
        
        c1.display(); // Static: 3, Instance: 1
        c2.display(); // Static: 3, Instance: 1
        c3.display(); // Static: 3, Instance: 1
    }
}

