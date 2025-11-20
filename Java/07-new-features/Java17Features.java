/**
 * Demonstrates Java 17 Features (LTS)
 * 
 * Major features:
 * - Sealed classes
 * - Pattern matching for switch (preview)
 * - Records (final)
 * - Text blocks (final)
 */
public class Java17Features {
    
    public static void main(String[] args) {
        System.out.println("=== Java 17 Features ===\n");
        
        demonstrateSealedClasses();
        demonstratePatternMatchingSwitch();
    }
    
    private static void demonstrateSealedClasses() {
        System.out.println("--- Sealed Classes ---");
        
        // Sealed class restricts which classes can extend it
        Shape circle = new Circle(5.0);
        Shape rectangle = new Rectangle(4.0, 6.0);
        
        System.out.println("Circle area: " + circle.calculateArea());
        System.out.println("Rectangle area: " + rectangle.calculateArea());
        
        System.out.println();
    }
    
    private static void demonstratePatternMatchingSwitch() {
        System.out.println("--- Pattern Matching for Switch (Preview) ---");
        
        Object obj = "Hello";
        
        // Pattern matching in switch (Java 17 preview)
        String result = switch (obj) {
            case String s -> "String: " + s;
            case Integer i -> "Integer: " + i;
            case null -> "Null";
            default -> "Unknown";
        };
        
        System.out.println("Result: " + result);
        
        // With guards
        String result2 = switch (obj) {
            case String s when s.length() > 5 -> "Long string";
            case String s -> "Short string";
            default -> "Not a string";
        };
        
        System.out.println("Result with guard: " + result2);
        
        System.out.println();
    }
}

// Sealed class - only Circle and Rectangle can extend
sealed class Shape permits Circle, Rectangle {
    public abstract double calculateArea();
}

// Must be final, sealed, or non-sealed
final class Circle extends Shape {
    private double radius;
    
    public Circle(double radius) {
        this.radius = radius;
    }
    
    @Override
    public double calculateArea() {
        return Math.PI * radius * radius;
    }
}

final class Rectangle extends Shape {
    private double width;
    private double height;
    
    public Rectangle(double width, double height) {
        this.width = width;
        this.height = height;
    }
    
    @Override
    public double calculateArea() {
        return width * height;
    }
}

