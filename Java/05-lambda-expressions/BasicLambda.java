import java.util.*;
import java.util.function.*;

/**
 * Demonstrates Basic Lambda Expressions in Java
 * 
 * Lambda Expression: Anonymous function
 * Syntax: (parameters) -> expression or { statements; }
 * 
 * Introduced in Java 8
 * Enables functional programming style
 * Works with functional interfaces
 */
public class BasicLambda {
    
    public static void main(String[] args) {
        System.out.println("=== Basic Lambda Examples ===\n");
        
        demonstrateBasicSyntax();
        demonstrateWithCollections();
        demonstrateVariableCapture();
        demonstrateReturnStatements();
        demonstrateMultipleParameters();
        demonstrateTypeInference();
    }
    
    private static void demonstrateBasicSyntax() {
        System.out.println("--- Basic Lambda Syntax ---");
        
        // Before Java 8: Anonymous inner class
        Runnable oldWay = new Runnable() {
            @Override
            public void run() {
                System.out.println("Old way: Anonymous inner class");
            }
        };
        oldWay.run();
        
        // Java 8+: Lambda expression
        Runnable newWay = () -> System.out.println("New way: Lambda expression");
        newWay.run();
        
        // Lambda with parameters
        Comparator<String> comparator = (s1, s2) -> s1.length() - s2.length();
        System.out.println("Compare 'Hello' and 'Hi': " + 
                         comparator.compare("Hello", "Hi"));
        
        System.out.println();
    }
    
    private static void demonstrateWithCollections() {
        System.out.println("--- Lambda with Collections ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie", "David");
        
        // forEach with lambda
        System.out.print("Names: ");
        names.forEach(name -> System.out.print(name + " "));
        System.out.println();
        
        // Filter with lambda (using removeIf)
        List<String> filtered = new ArrayList<>(names);
        filtered.removeIf(name -> name.length() > 5);
        System.out.println("Names with length <= 5: " + filtered);
        
        // Sort with lambda
        List<String> sorted = new ArrayList<>(names);
        sorted.sort((s1, s2) -> s2.compareTo(s1)); // Reverse alphabetical
        System.out.println("Sorted (descending): " + sorted);
        
        System.out.println();
    }
    
    private static void demonstrateVariableCapture() {
        System.out.println("--- Variable Capture ---");
        
        // Local variable (must be effectively final)
        final String prefix = "Hello, ";
        // String prefix = "Hello, "; // Also works if not reassigned
        
        // Lambda can capture local variables
        Consumer<String> greeter = name -> System.out.println(prefix + name);
        greeter.accept("Alice");
        greeter.accept("Bob");
        
        // Cannot modify captured variable
        int count = 0;
        // Consumer<String> counter = name -> count++; // ERROR: count must be final
        
        // Instance variables can be modified
        LambdaExample example = new LambdaExample();
        example.demonstrateInstanceVariableCapture();
        
        System.out.println();
    }
    
    private static void demonstrateReturnStatements() {
        System.out.println("--- Return Statements ---");
        
        // Single expression - return is implicit
        Function<Integer, Integer> square = x -> x * x;
        System.out.println("Square of 5: " + square.apply(5));
        
        // Block with explicit return
        Function<Integer, Integer> squareWithBlock = x -> {
            int result = x * x;
            return result;
        };
        System.out.println("Square of 6: " + squareWithBlock.apply(6));
        
        // Multiple statements
        Function<String, String> process = str -> {
            String upper = str.toUpperCase();
            String reversed = new StringBuilder(upper).reverse().toString();
            return reversed;
        };
        System.out.println("Process 'Hello': " + process.apply("Hello"));
        
        System.out.println();
    }
    
    private static void demonstrateMultipleParameters() {
        System.out.println("--- Multiple Parameters ---");
        
        // Two parameters
        BiFunction<Integer, Integer, Integer> add = (a, b) -> a + b;
        System.out.println("Add 5 and 3: " + add.apply(5, 3));
        
        // Type can be explicit
        BiFunction<Integer, Integer, Integer> multiply = 
            (Integer a, Integer b) -> a * b;
        System.out.println("Multiply 4 and 7: " + multiply.apply(4, 7));
        
        // No parameters
        Supplier<String> supplier = () -> "Hello from supplier";
        System.out.println(supplier.get());
        
        // Three parameters (custom functional interface)
        TriFunction<Integer, Integer, Integer, Integer> sum = 
            (a, b, c) -> a + b + c;
        System.out.println("Sum of 1, 2, 3: " + sum.apply(1, 2, 3));
        
        System.out.println();
    }
    
    private static void demonstrateTypeInference() {
        System.out.println("--- Type Inference ---");
        
        // Type inferred from context
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        
        // Type can be omitted (inferred)
        names.sort((s1, s2) -> s1.compareTo(s2));
        
        // Type can be explicit
        names.sort((String s1, String s2) -> s1.compareTo(s2));
        
        // Mixed: some types explicit, some inferred
        Map<String, Integer> map = new HashMap<>();
        map.put("One", 1);
        map.put("Two", 2);
        
        map.forEach((key, value) -> System.out.println(key + " = " + value));
        
        System.out.println();
    }
}

/**
 * Example class demonstrating instance variable capture
 */
class LambdaExample {
    private int instanceCount = 0;
    
    public void demonstrateInstanceVariableCapture() {
        // Can modify instance variables
        Consumer<String> incrementer = name -> {
            instanceCount++;
            System.out.println(name + " - Count: " + instanceCount);
        };
        
        incrementer.accept("First");
        incrementer.accept("Second");
    }
}

/**
 * Custom functional interface for three parameters
 */
@FunctionalInterface
interface TriFunction<T, U, V, R> {
    R apply(T t, U u, V v);
}

/**
 * Key Points:
 * 
 * 1. Lambda expressions are anonymous functions
 * 2. Syntax: (parameters) -> expression or { statements; }
 * 3. Work with functional interfaces (one abstract method)
 * 4. Type inference: compiler infers types from context
 * 5. Can capture local variables (must be effectively final)
 * 6. Can access and modify instance variables
 * 7. Return statement optional for single expression
 * 8. Parentheses optional for single parameter
 * 9. Braces required for multiple statements
 * 10. More concise than anonymous inner classes
 */

