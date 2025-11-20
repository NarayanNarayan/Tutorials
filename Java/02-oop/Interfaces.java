/**
 * Demonstrates Interfaces in Java
 * 
 * Interface: Contract that classes must follow
 * 
 * Features:
 * - Method signatures (before Java 8)
 * - Default methods (Java 8+)
 * - Static methods (Java 8+)
 * - Private methods (Java 9+)
 * - Constants (public static final)
 * - Multiple inheritance through interfaces
 * 
 * Key concepts:
 * - interface keyword
 * - implements keyword
 * - Default methods
 * - Static methods
 * - Functional interfaces
 * - Marker interfaces
 */
public class Interfaces {
    
    public static void main(String[] args) {
        System.out.println("=== Interfaces Examples ===\n");
        
        demonstrateBasicInterface();
        demonstrateMultipleInterfaces();
        demonstrateDefaultMethods();
        demonstrateStaticMethods();
        demonstrateInterfaceInheritance();
        demonstrateFunctionalInterface();
    }
    
    private static void demonstrateBasicInterface() {
        System.out.println("--- Basic Interface ---");
        
        // Cannot instantiate interface
        // Drawable drawable = new Drawable(); // ERROR
        
        // Implement interface
        Circle circle = new Circle(5.0);
        Rectangle rectangle = new Rectangle(4.0, 6.0);
        
        circle.draw();
        System.out.println("Circle area: " + circle.calculateArea());
        
        rectangle.draw();
        System.out.println("Rectangle area: " + rectangle.calculateArea());
        
        // Using interface reference
        Drawable[] shapes = {circle, rectangle};
        for (Drawable shape : shapes) {
            shape.draw();
        }
        
        System.out.println();
    }
    
    private static void demonstrateMultipleInterfaces() {
        System.out.println("--- Multiple Interfaces ---");
        
        SmartPhone phone = new SmartPhone("iPhone", "15 Pro");
        phone.call();
        phone.sendMessage();
        phone.takePhoto();
        phone.browseInternet();
        
        System.out.println();
    }
    
    private static void demonstrateDefaultMethods() {
        System.out.println("--- Default Methods (Java 8+) ---");
        
        ModernCalculator calc1 = new BasicCalculator();
        ModernCalculator calc2 = new ScientificCalculator();
        
        System.out.println("Basic Calculator:");
        System.out.println("Add: " + calc1.add(10, 5));
        System.out.println("Multiply: " + calc1.multiply(10, 5));
        calc1.displayResult(calc1.add(10, 5)); // Default method
        
        System.out.println("\nScientific Calculator:");
        System.out.println("Add: " + calc2.add(10, 5));
        System.out.println("Power: " + calc2.power(2, 3));
        calc2.displayResult(calc2.power(2, 3)); // Default method
        
        System.out.println();
    }
    
    private static void demonstrateStaticMethods() {
        System.out.println("--- Static Methods in Interfaces (Java 8+) ---");
        
        // Call static method directly on interface
        int max = MathUtils.max(10, 20, 15);
        System.out.println("Max of 10, 20, 15: " + max);
        
        double average = MathUtils.average(10, 20, 30);
        System.out.println("Average of 10, 20, 30: " + average);
        
        System.out.println();
    }
    
    private static void demonstrateInterfaceInheritance() {
        System.out.println("--- Interface Inheritance ---");
        
        AdvancedDrawable advanced = new AdvancedShape();
        advanced.draw();
        advanced.draw3D();
        advanced.animate();
        
        System.out.println();
    }
    
    private static void demonstrateFunctionalInterface() {
        System.out.println("--- Functional Interface ---");
        
        // Lambda expression (covered in detail in lambda-expressions folder)
        Calculator func = (a, b) -> a + b;
        System.out.println("Lambda add(5, 3): " + func.calculate(5, 3));
        
        Calculator multiply = (a, b) -> a * b;
        System.out.println("Lambda multiply(5, 3): " + multiply.calculate(5, 3));
        
        System.out.println();
    }
}

/**
 * Basic interface - only method signatures
 */
interface Drawable {
    // Constant (implicitly public static final)
    String DEFAULT_COLOR = "Black";
    
    // Method signature (implicitly public abstract)
    void draw();
    
    double calculateArea();
}

/**
 * Class implementing interface
 */
class Circle implements Drawable {
    private double radius;
    
    public Circle(double radius) {
        this.radius = radius;
    }
    
    @Override
    public void draw() {
        System.out.println("Drawing a circle with radius " + radius);
    }
    
    @Override
    public double calculateArea() {
        return Math.PI * radius * radius;
    }
}

class Rectangle implements Drawable {
    private double width;
    private double height;
    
    public Rectangle(double width, double height) {
        this.width = width;
        this.height = height;
    }
    
    @Override
    public void draw() {
        System.out.println("Drawing a rectangle " + width + "x" + height);
    }
    
    @Override
    public double calculateArea() {
        return width * height;
    }
}

/**
 * Multiple interfaces example
 */
interface Phone {
    void call();
    void sendMessage();
}

interface Camera {
    void takePhoto();
}

interface Internet {
    void browseInternet();
}

class SmartPhone implements Phone, Camera, Internet {
    private String brand;
    private String model;
    
    public SmartPhone(String brand, String model) {
        this.brand = brand;
        this.model = model;
    }
    
    @Override
    public void call() {
        System.out.println(brand + " " + model + " is making a call");
    }
    
    @Override
    public void sendMessage() {
        System.out.println(brand + " " + model + " is sending a message");
    }
    
    @Override
    public void takePhoto() {
        System.out.println(brand + " " + model + " is taking a photo");
    }
    
    @Override
    public void browseInternet() {
        System.out.println(brand + " " + model + " is browsing the internet");
    }
}

/**
 * Interface with default methods (Java 8+)
 */
interface ModernCalculator {
    // Abstract method
    int add(int a, int b);
    
    // Default method - has implementation
    default int multiply(int a, int b) {
        return a * b;
    }
    
    // Default method
    default void displayResult(int result) {
        System.out.println("Result: " + result);
    }
}

class BasicCalculator implements ModernCalculator {
    @Override
    public int add(int a, int b) {
        return a + b;
    }
    // multiply() and displayResult() use default implementation
}

class ScientificCalculator implements ModernCalculator {
    @Override
    public int add(int a, int b) {
        return a + b;
    }
    
    // Override default method
    @Override
    public int multiply(int a, int b) {
        System.out.println("Using scientific multiplication");
        return a * b;
    }
    
    // Additional method
    public double power(double base, double exponent) {
        return Math.pow(base, exponent);
    }
}

/**
 * Interface with static methods (Java 8+)
 */
interface MathUtils {
    // Static method - called on interface, not instance
    static int max(int a, int b, int c) {
        return Math.max(Math.max(a, b), c);
    }
    
    static double average(double... numbers) {
        double sum = 0;
        for (double num : numbers) {
            sum += num;
        }
        return sum / numbers.length;
    }
}

/**
 * Interface inheritance
 */
interface ThreeDimensional {
    void draw3D();
}

// Interface extending another interface
interface AdvancedDrawable extends Drawable, ThreeDimensional {
    void animate();
}

class AdvancedShape implements AdvancedDrawable {
    @Override
    public void draw() {
        System.out.println("Drawing 2D shape");
    }
    
    @Override
    public void draw3D() {
        System.out.println("Drawing 3D shape");
    }
    
    @Override
    public void animate() {
        System.out.println("Animating shape");
    }
}

/**
 * Functional interface - has exactly one abstract method
 * Can be used with lambda expressions
 */
@FunctionalInterface
interface Calculator {
    int calculate(int a, int b);
    // Can have default and static methods
    default void printResult(int result) {
        System.out.println("Result: " + result);
    }
}

/**
 * Marker interface - no methods (rarely used now)
 */
interface Serializable {
    // Empty interface - marks class as serializable
}

/**
 * Key Points:
 * 
 * 1. Interfaces define contracts, not implementation
 * 2. Classes implement interfaces using 'implements' keyword
 * 3. A class can implement multiple interfaces
 * 4. Interfaces can extend other interfaces
 * 5. Default methods provide default implementation (Java 8+)
 * 6. Static methods can be called on interface (Java 8+)
 * 7. All interface methods are public by default
 * 8. All interface variables are public static final by default
 * 9. Functional interfaces have exactly one abstract method
 * 10. Use interfaces for contracts, abstract classes for shared code
 */

