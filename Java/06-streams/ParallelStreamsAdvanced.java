import java.util.*;
import java.util.concurrent.*;
import java.util.stream.*;

/**
 * Demonstrates Advanced Parallel Stream Concepts
 * 
 * Advanced topics:
 * - Custom thread pools
 * - Unordered operations
 * - Stateful vs stateless operations
 * - Performance optimization
 * - Common pitfalls
 */
public class ParallelStreamsAdvanced {
    
    public static void main(String[] args) throws Exception {
        System.out.println("=== Advanced Parallel Streams ===\n");
        
        demonstrateCustomThreadPool();
        demonstrateUnordered();
        demonstrateStatefulVsStateless();
        demonstratePerformanceOptimization();
        demonstrateCommonPitfalls();
    }
    
    private static void demonstrateCustomThreadPool() throws Exception {
        System.out.println("--- Custom Thread Pool ---");
        
        // Parallel streams use common ForkJoinPool
        // To use custom pool, submit task to ExecutorService
        
        ForkJoinPool customPool = new ForkJoinPool(4);
        
        List<Integer> numbers = IntStream.range(1, 1000000)
            .boxed()
            .collect(Collectors.toList());
        
        long start = System.currentTimeMillis();
        Long sum = customPool.submit(() ->
            numbers.parallelStream()
                .mapToLong(Integer::longValue)
                .sum()
        ).get();
        long time = System.currentTimeMillis() - start;
        
        System.out.println("Sum with custom pool: " + sum + " (" + time + "ms)");
        customPool.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateUnordered() {
        System.out.println("--- Unordered Operations ---");
        
        List<Integer> numbers = IntStream.range(1, 1000000)
            .boxed()
            .collect(Collectors.toList());
        
        // Unordered can improve performance
        long start = System.currentTimeMillis();
        long count1 = numbers.parallelStream()
            .unordered()
            .filter(n -> n % 2 == 0)
            .count();
        long time1 = System.currentTimeMillis() - start;
        
        start = System.currentTimeMillis();
        long count2 = numbers.parallelStream()
            .filter(n -> n % 2 == 0)
            .count();
        long time2 = System.currentTimeMillis() - start;
        
        System.out.println("Unordered: " + count1 + " (" + time1 + "ms)");
        System.out.println("Ordered: " + count2 + " (" + time2 + "ms)");
        System.out.println("Note: unordered() can improve performance when order doesn't matter");
        
        System.out.println();
    }
    
    private static void demonstrateStatefulVsStateless() {
        System.out.println("--- Stateful vs Stateless Operations ---");
        
        List<Integer> numbers = IntStream.range(1, 100)
            .boxed()
            .collect(Collectors.toList());
        
        // Stateless operations (safe for parallel)
        System.out.println("Stateless operations (safe):");
        System.out.println("- map, filter, flatMap");
        long sum = numbers.parallelStream()
            .map(n -> n * 2)  // Stateless
            .filter(n -> n % 4 == 0)  // Stateless
            .mapToLong(Integer::longValue)
            .sum();
        System.out.println("Result: " + sum);
        
        // Stateful operations (may have issues)
        System.out.println("\nStateful operations (be careful):");
        System.out.println("- sorted, distinct, limit, skip");
        List<Integer> sorted = numbers.parallelStream()
            .sorted()  // Stateful but thread-safe
            .collect(Collectors.toList());
        System.out.println("Sorted size: " + sorted.size());
        
        System.out.println();
    }
    
    private static void demonstratePerformanceOptimization() {
        System.out.println("--- Performance Optimization Tips ---");
        
        List<Integer> numbers = IntStream.range(1, 10000000)
            .boxed()
            .collect(Collectors.toList());
        
        // Tip 1: Filter early
        long start = System.currentTimeMillis();
        long count1 = numbers.parallelStream()
            .map(n -> n * 2)  // Expensive operation first
            .filter(n -> n % 2 == 0)  // Filter after
            .count();
        long time1 = System.currentTimeMillis() - start;
        
        start = System.currentTimeMillis();
        long count2 = numbers.parallelStream()
            .filter(n -> n % 2 == 0)  // Filter first
            .map(n -> n * 2)  // Then map
            .count();
        long time2 = System.currentTimeMillis() - start;
        
        System.out.println("Map then filter: " + time1 + "ms");
        System.out.println("Filter then map: " + time2 + "ms");
        System.out.println("Tip: Filter early to reduce work");
        
        // Tip 2: Use primitive streams
        start = System.currentTimeMillis();
        long sum1 = numbers.stream()
            .mapToInt(Integer::intValue)
            .sum();
        long time3 = System.currentTimeMillis() - start;
        
        start = System.currentTimeMillis();
        long sum2 = numbers.stream()
            .reduce(0, Integer::sum);
        long time4 = System.currentTimeMillis() - start;
        
        System.out.println("\nPrimitive stream: " + time3 + "ms");
        System.out.println("Boxed stream: " + time4 + "ms");
        System.out.println("Tip: Use primitive streams for better performance");
        
        System.out.println();
    }
    
    private static void demonstrateCommonPitfalls() {
        System.out.println("--- Common Pitfalls ---");
        
        System.out.println("1. Shared Mutable State:");
        System.out.println("   List<Integer> list = new ArrayList<>();");
        System.out.println("   numbers.parallelStream().forEach(list::add); // WRONG!");
        System.out.println("   Use: collect(Collectors.toList())");
        
        System.out.println("\n2. Side Effects:");
        System.out.println("   int count = 0;");
        System.out.println("   numbers.parallelStream().forEach(n -> count++); // WRONG!");
        System.out.println("   Use: count() terminal operation");
        
        System.out.println("\n3. Order Assumptions:");
        System.out.println("   numbers.parallelStream().forEach(System.out::println);");
        System.out.println("   Order not guaranteed!");
        System.out.println("   Use: forEachOrdered() if order matters");
        
        System.out.println("\n4. Small Datasets:");
        System.out.println("   Small lists (< 10000 elements) may be slower");
        System.out.println("   Overhead of parallelization > benefit");
        
        System.out.println("\n5. Blocking Operations:");
        System.out.println("   Don't use parallel streams for I/O operations");
        System.out.println("   Parallel streams are for CPU-intensive tasks");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * Advanced Concepts:
 * 1. Custom thread pools via ForkJoinPool
 * 2. unordered() for better performance when order doesn't matter
 * 3. Stateless operations are safe and efficient
 * 4. Stateful operations need careful consideration
 * 5. Filter early to reduce work
 * 6. Use primitive streams for better performance
 * 7. Avoid shared mutable state
 * 8. Avoid side effects
 * 9. Don't assume order
 * 10. Consider dataset size
 * 
 * Best Practices:
 * - Use for large, CPU-intensive datasets
 * - Prefer stateless operations
 * - Filter early in pipeline
 * - Use primitive streams
 * - Avoid shared mutable state
 * - Use collect() for accumulation
 * - Consider unordered() when order doesn't matter
 */

