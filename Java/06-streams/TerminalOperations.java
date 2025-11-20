import java.util.*;
import java.util.stream.*;

/**
 * Demonstrates Terminal Operations in Java Streams
 * 
 * Terminal Operations: Produce result, consume stream
 * Characteristics:
 * - Eager: Execute immediately
 * - Consume stream (stream cannot be reused after)
 * - Return non-stream result
 */
public class TerminalOperations {
    
    public static void main(String[] args) {
        System.out.println("=== Terminal Operations Examples ===\n");
        
        demonstrateCollect();
        demonstrateForEach();
        demonstrateReduce();
        demonstrateFindOperations();
        demonstrateMatchOperations();
        demonstrateCountAndSum();
        demonstrateMinMax();
        demonstrateToArray();
    }
    
    private static void demonstrateCollect() {
        System.out.println("--- collect() - Collect to Collection ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie", "David");
        
        // Collect to List
        List<String> list = names.stream()
            .filter(s -> s.length() > 3)
            .collect(Collectors.toList());
        System.out.println("List: " + list);
        
        // Collect to Set
        Set<String> set = names.stream()
            .collect(Collectors.toSet());
        System.out.println("Set: " + set);
        
        // Collect to Map
        Map<String, Integer> map = names.stream()
            .collect(Collectors.toMap(
                s -> s,
                String::length
            ));
        System.out.println("Map: " + map);
        
        // Collect with grouping
        Map<Integer, List<String>> grouped = names.stream()
            .collect(Collectors.groupingBy(String::length));
        System.out.println("Grouped by length: " + grouped);
        
        // Collect with joining
        String joined = names.stream()
            .collect(Collectors.joining(", "));
        System.out.println("Joined: " + joined);
        
        // Collect with summarizing
        IntSummaryStatistics stats = names.stream()
            .mapToInt(String::length)
            .summaryStatistics();
        System.out.println("Stats: " + stats);
        
        System.out.println();
    }
    
    private static void demonstrateForEach() {
        System.out.println("--- forEach() - Perform Action ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        
        // ForEach
        System.out.print("Names: ");
        names.stream().forEach(s -> System.out.print(s + " "));
        System.out.println();
        
        // ForEachOrdered (for parallel streams)
        System.out.print("Ordered: ");
        names.parallelStream().forEachOrdered(s -> System.out.print(s + " "));
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateReduce() {
        System.out.println("--- reduce() - Reduce to Single Value ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5);
        
        // Sum with reduce
        Optional<Integer> sum = numbers.stream()
            .reduce((a, b) -> a + b);
        System.out.println("Sum: " + sum.orElse(0));
        
        // Sum with identity
        Integer sumWithIdentity = numbers.stream()
            .reduce(0, (a, b) -> a + b);
        System.out.println("Sum with identity: " + sumWithIdentity);
        
        // Product
        Integer product = numbers.stream()
            .reduce(1, (a, b) -> a * b);
        System.out.println("Product: " + product);
        
        // Max
        Optional<Integer> max = numbers.stream()
            .reduce(Integer::max);
        System.out.println("Max: " + max.orElse(0));
        
        // String concatenation
        List<String> words = Arrays.asList("Hello", "World", "Java");
        String concatenated = words.stream()
            .reduce("", (a, b) -> a + " " + b);
        System.out.println("Concatenated: " + concatenated.trim());
        
        System.out.println();
    }
    
    private static void demonstrateFindOperations() {
        System.out.println("--- findFirst() and findAny() ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Find first even
        Optional<Integer> firstEven = numbers.stream()
            .filter(n -> n % 2 == 0)
            .findFirst();
        System.out.println("First even: " + firstEven.orElse(-1));
        
        // Find any (useful for parallel streams)
        Optional<Integer> anyEven = numbers.parallelStream()
            .filter(n -> n % 2 == 0)
            .findAny();
        System.out.println("Any even: " + anyEven.orElse(-1));
        
        // Handle Optional
        firstEven.ifPresent(n -> System.out.println("Found: " + n));
        
        System.out.println();
    }
    
    private static void demonstrateMatchOperations() {
        System.out.println("--- anyMatch(), allMatch(), noneMatch() ---");
        
        List<Integer> numbers = Arrays.asList(2, 4, 6, 8, 10);
        
        // Any match
        boolean anyGreaterThan5 = numbers.stream()
            .anyMatch(n -> n > 5);
        System.out.println("Any > 5: " + anyGreaterThan5);
        
        // All match
        boolean allEven = numbers.stream()
            .allMatch(n -> n % 2 == 0);
        System.out.println("All even: " + allEven);
        
        // None match
        boolean noneOdd = numbers.stream()
            .noneMatch(n -> n % 2 != 0);
        System.out.println("None odd: " + noneOdd);
        
        List<Integer> mixed = Arrays.asList(1, 2, 3, 4, 5);
        System.out.println("Mixed list - All even: " + 
                         mixed.stream().allMatch(n -> n % 2 == 0));
        
        System.out.println();
    }
    
    private static void demonstrateCountAndSum() {
        System.out.println("--- count() and sum() ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5);
        
        // Count
        long count = numbers.stream().count();
        System.out.println("Count: " + count);
        
        // Sum (IntStream)
        int sum = numbers.stream()
            .mapToInt(Integer::intValue)
            .sum();
        System.out.println("Sum: " + sum);
        
        // Average
        OptionalDouble average = numbers.stream()
            .mapToInt(Integer::intValue)
            .average();
        System.out.println("Average: " + average.orElse(0));
        
        System.out.println();
    }
    
    private static void demonstrateMinMax() {
        System.out.println("--- min() and max() ---");
        
        List<Integer> numbers = Arrays.asList(5, 2, 8, 1, 9, 3);
        
        // Min
        Optional<Integer> min = numbers.stream()
            .min(Integer::compare);
        System.out.println("Min: " + min.orElse(-1));
        
        // Max
        Optional<Integer> max = numbers.stream()
            .max(Integer::compare);
        System.out.println("Max: " + max.orElse(-1));
        
        // With custom comparator
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        Optional<String> longest = names.stream()
            .max(Comparator.comparing(String::length));
        System.out.println("Longest name: " + longest.orElse(""));
        
        System.out.println();
    }
    
    private static void demonstrateToArray() {
        System.out.println("--- toArray() - Convert to Array ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        
        // To array
        String[] array = names.stream()
            .toArray(String[]::new);
        System.out.println("Array: " + Arrays.toString(array));
        
        // To int array
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5);
        int[] intArray = numbers.stream()
            .mapToInt(Integer::intValue)
            .toArray();
        System.out.println("Int array: " + Arrays.toString(intArray));
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * Terminal Operations:
 * - collect(Collector): Collect to collection
 * - forEach(Consumer): Perform action on each element
 * - reduce(): Reduce to single value
 * - findFirst(): Find first element
 * - findAny(): Find any element (parallel)
 * - anyMatch(Predicate): Check if any matches
 * - allMatch(Predicate): Check if all match
 * - noneMatch(Predicate): Check if none match
 * - count(): Count elements
 * - sum(): Sum elements (primitive streams)
 * - min(Comparator): Find minimum
 * - max(Comparator): Find maximum
 * - toArray(): Convert to array
 * 
 * Characteristics:
 * - Eager execution
 * - Consume stream (cannot reuse)
 * - Return non-stream result
 * - Trigger execution of intermediate operations
 */

