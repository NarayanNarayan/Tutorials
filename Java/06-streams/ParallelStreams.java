import java.util.*;
import java.util.stream.*;

/**
 * Demonstrates Parallel Streams in Java
 * 
 * Parallel Streams: Process elements in parallel for better performance
 * 
 * Creation:
 * - collection.parallelStream()
 * - stream.parallel()
 * 
 * Considerations:
 * - Use for large datasets
 * - Operations must be thread-safe
 * - Overhead for small datasets
 * - Order may not be preserved
 */
public class ParallelStreams {
    
    public static void main(String[] args) {
        System.out.println("=== Parallel Streams Examples ===\n");
        
        demonstrateBasicParallel();
        demonstratePerformanceComparison();
        demonstrateOrdering();
        demonstrateThreadSafety();
        demonstrateWhenToUse();
    }
    
    private static void demonstrateBasicParallel() {
        System.out.println("--- Basic Parallel Stream ---");
        
        List<Integer> numbers = IntStream.range(1, 1000000)
            .boxed()
            .collect(Collectors.toList());
        
        // Sequential stream
        long start = System.currentTimeMillis();
        long sequentialSum = numbers.stream()
            .mapToLong(Integer::longValue)
            .sum();
        long sequentialTime = System.currentTimeMillis() - start;
        
        // Parallel stream
        start = System.currentTimeMillis();
        long parallelSum = numbers.parallelStream()
            .mapToLong(Integer::longValue)
            .sum();
        long parallelTime = System.currentTimeMillis() - start;
        
        System.out.println("Sequential sum: " + sequentialSum + " (" + sequentialTime + "ms)");
        System.out.println("Parallel sum: " + parallelSum + " (" + parallelTime + "ms)");
        
        // Check if parallel
        System.out.println("Is parallel: " + numbers.parallelStream().isParallel());
        System.out.println("Is sequential: " + numbers.stream().isParallel());
        
        System.out.println();
    }
    
    private static void demonstratePerformanceComparison() {
        System.out.println("--- Performance Comparison ---");
        
        List<Integer> largeList = IntStream.range(1, 10000000)
            .boxed()
            .collect(Collectors.toList());
        
        // Sequential filtering
        long start = System.currentTimeMillis();
        long sequentialCount = largeList.stream()
            .filter(n -> n % 2 == 0)
            .count();
        long sequentialTime = System.currentTimeMillis() - start;
        
        // Parallel filtering
        start = System.currentTimeMillis();
        long parallelCount = largeList.parallelStream()
            .filter(n -> n % 2 == 0)
            .count();
        long parallelTime = System.currentTimeMillis() - start;
        
        System.out.println("Sequential count: " + sequentialCount + " (" + sequentialTime + "ms)");
        System.out.println("Parallel count: " + parallelCount + " (" + parallelTime + "ms)");
        System.out.println("Speedup: " + (double)sequentialTime / parallelTime + "x");
        
        System.out.println();
    }
    
    private static void demonstrateOrdering() {
        System.out.println("--- Ordering in Parallel Streams ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Sequential - order preserved
        System.out.print("Sequential: ");
        numbers.stream()
            .forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        // Parallel - order may not be preserved
        System.out.print("Parallel (unordered): ");
        numbers.parallelStream()
            .forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        // Parallel with forEachOrdered
        System.out.print("Parallel (ordered): ");
        numbers.parallelStream()
            .forEachOrdered(n -> System.out.print(n + " "));
        System.out.println();
        
        // Collect preserves order
        List<Integer> collected = numbers.parallelStream()
            .map(n -> n * 2)
            .collect(Collectors.toList());
        System.out.println("Collected (order preserved): " + collected);
        
        System.out.println();
    }
    
    private static void demonstrateThreadSafety() {
        System.out.println("--- Thread Safety ---");
        
        // Thread-safe operations
        List<Integer> numbers = IntStream.range(1, 1000)
            .boxed()
            .collect(Collectors.toList());
        
        // Safe: Stateless operations
        long sum = numbers.parallelStream()
            .mapToLong(Integer::longValue)
            .sum();
        System.out.println("Sum (thread-safe): " + sum);
        
        // Unsafe: Stateful operations
        List<Integer> unsafe = new ArrayList<>();
        try {
            numbers.parallelStream()
                .forEach(unsafe::add); // Not thread-safe!
            System.out.println("Unsafe size: " + unsafe.size());
        } catch (Exception e) {
            System.out.println("Error: " + e.getClass().getSimpleName());
        }
        
        // Safe: Use collect
        List<Integer> safe = numbers.parallelStream()
            .collect(Collectors.toList());
        System.out.println("Safe size: " + safe.size());
        
        System.out.println();
    }
    
    private static void demonstrateWhenToUse() {
        System.out.println("--- When to Use Parallel Streams ---");
        
        System.out.println("Use parallel streams when:");
        System.out.println("1. Large datasets (millions of elements)");
        System.out.println("2. CPU-intensive operations");
        System.out.println("3. Operations are independent");
        System.out.println("4. No shared mutable state");
        
        System.out.println("\nAvoid parallel streams when:");
        System.out.println("1. Small datasets (overhead > benefit)");
        System.out.println("2. I/O-bound operations");
        System.out.println("3. Order matters and expensive to maintain");
        System.out.println("4. Operations have side effects");
        System.out.println("5. Shared mutable state");
        
        // Example: Good use case
        List<Integer> largeList = IntStream.range(1, 10000000)
            .boxed()
            .collect(Collectors.toList());
        
        long start = System.currentTimeMillis();
        long count = largeList.parallelStream()
            .filter(n -> n % 2 == 0)
            .map(n -> n * n)
            .count();
        long time = System.currentTimeMillis() - start;
        
        System.out.println("\nLarge dataset processing: " + count + " elements in " + time + "ms");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Parallel streams process elements concurrently
 * 2. Created with parallelStream() or parallel()
 * 3. Use ForkJoinPool for execution
 * 4. Order may not be preserved (use forEachOrdered)
 * 5. Operations must be thread-safe
 * 6. Stateless operations are safe
 * 7. Stateful operations need synchronization
 * 8. Overhead for small datasets
 * 9. Best for CPU-intensive, large datasets
 * 10. Can be converted back with sequential()
 * 
 * Performance Tips:
 * - Use for datasets with 10000+ elements
 * - Prefer stateless operations
 * - Avoid shared mutable state
 * - Use collect() instead of forEach() for accumulation
 * - Consider unordered() for better performance
 */

