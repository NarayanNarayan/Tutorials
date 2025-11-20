import java.util.*;

/**
 * Demonstrates Java 9 Features
 * 
 * Major features:
 * - Modules (Project Jigsaw)
 * - Private methods in interfaces
 * - Factory methods for collections
 * - Process API improvements
 * - Stream API improvements
 */
public class Java9Features {
    
    public static void main(String[] args) {
        System.out.println("=== Java 9 Features ===\n");
        
        demonstratePrivateMethodsInInterfaces();
        demonstrateFactoryMethods();
        demonstrateStreamImprovements();
    }
    
    private static void demonstratePrivateMethodsInInterfaces() {
        System.out.println("--- Private Methods in Interfaces ---");
        
        Calculator calc = new BasicCalculator();
        System.out.println("Add: " + calc.add(5, 3));
        System.out.println("Multiply: " + calc.multiply(5, 3));
        
        System.out.println();
    }
    
    private static void demonstrateFactoryMethods() {
        System.out.println("--- Factory Methods for Collections ---");
        
        // Immutable lists
        List<String> list = List.of("A", "B", "C");
        System.out.println("List: " + list);
        // list.add("D"); // ERROR: UnsupportedOperationException
        
        // Immutable sets
        Set<String> set = Set.of("A", "B", "C");
        System.out.println("Set: " + set);
        
        // Immutable maps
        Map<String, Integer> map = Map.of("One", 1, "Two", 2, "Three", 3);
        System.out.println("Map: " + map);
        
        // Map.ofEntries for more entries
        Map<String, Integer> map2 = Map.ofEntries(
            Map.entry("A", 1),
            Map.entry("B", 2),
            Map.entry("C", 3)
        );
        System.out.println("Map2: " + map2);
        
        System.out.println();
    }
    
    private static void demonstrateStreamImprovements() {
        System.out.println("--- Stream API Improvements ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // takeWhile (Java 9)
        List<Integer> takeWhile = numbers.stream()
            .takeWhile(n -> n < 5)
            .toList();
        System.out.println("takeWhile (< 5): " + takeWhile);
        
        // dropWhile (Java 9)
        List<Integer> dropWhile = numbers.stream()
            .dropWhile(n -> n < 5)
            .toList();
        System.out.println("dropWhile (< 5): " + dropWhile);
        
        System.out.println();
    }
}

interface Calculator {
    int add(int a, int b);
    
    default int multiply(int a, int b) {
        return validateAndMultiply(a, b);
    }
    
    // Private method in interface (Java 9)
    private int validateAndMultiply(int a, int b) {
        if (a < 0 || b < 0) {
            throw new IllegalArgumentException("Negative numbers not allowed");
        }
        return a * b;
    }
}

class BasicCalculator implements Calculator {
    @Override
    public int add(int a, int b) {
        return a + b;
    }
}

