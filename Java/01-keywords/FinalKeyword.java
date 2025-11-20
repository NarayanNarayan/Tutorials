/**
 * Demonstrates the 'final' keyword in Java
 * 
 * final can be used with:
 * 1. Variables - makes them constants (cannot be reassigned)
 * 2. Methods - prevents overriding in subclasses
 * 3. Classes - prevents inheritance
 */
public class FinalKeyword {
    
    // Final variable - must be initialized
    private final int finalVariable = 10;
    
    // Final variable initialized in constructor
    private final String name;
    
    // Final static variable (constant)
    public static final double PI = 3.14159;
    
    // Final reference variable (reference cannot change, but object can be modified)
    private final StringBuilder finalReference = new StringBuilder("Hello");
    
    public FinalKeyword(String name) {
        this.name = name; // Can initialize final variable in constructor
        // this.finalVariable = 20; // ERROR: Cannot reassign final variable
    }
    
    // Final method - cannot be overridden
    public final void finalMethod() {
        System.out.println("This method cannot be overridden");
    }
    
    // Regular method that can be overridden
    public void regularMethod() {
        System.out.println("This can be overridden");
    }
    
    public void demonstrateFinalReference() {
        // finalReference = new StringBuilder("New"); // ERROR: Cannot reassign
        finalReference.append(" World"); // OK: Can modify the object
        System.out.println("Final reference content: " + finalReference);
    }
    
    public static void main(String[] args) {
        System.out.println("=== Final Keyword Examples ===\n");
        
        // Final variable example
        FinalKeyword obj = new FinalKeyword("Java");
        System.out.println("Final variable: " + obj.finalVariable);
        System.out.println("Final name: " + obj.name);
        System.out.println("Final static constant PI: " + PI);
        
        // Final reference example
        obj.demonstrateFinalReference();
        
        // Final method example
        obj.finalMethod();
        
        // Final in method parameters
        demonstrateFinalParameter("Test");
        
        // Final in enhanced for loop
        int[] numbers = {1, 2, 3, 4, 5};
        for (final int num : numbers) {
            System.out.print(num + " ");
        }
        System.out.println();
    }
    
    // Final parameter - cannot be reassigned in method
    public static void demonstrateFinalParameter(final String param) {
        // param = "Changed"; // ERROR: Cannot reassign final parameter
        System.out.println("Final parameter value: " + param);
    }
}

// Final class - cannot be extended
final class FinalClass {
    public void display() {
        System.out.println("This is a final class");
    }
}

// This would cause a compilation error:
// class ExtendedFinalClass extends FinalClass { }

// Example of class that extends a non-final class
class ParentClass {
    public final void finalMethod() {
        System.out.println("Final method in parent");
    }
    
    public void regularMethod() {
        System.out.println("Regular method in parent");
    }
}

class ChildClass extends ParentClass {
    // Cannot override final method
    // public void finalMethod() { } // ERROR
    
    // Can override regular method
    @Override
    public void regularMethod() {
        System.out.println("Regular method overridden in child");
    }
}

