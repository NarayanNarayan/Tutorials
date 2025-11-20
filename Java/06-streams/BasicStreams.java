import java.util.*;
import java.util.stream.*;

/**
 * Demonstrates Basic Streams in Java
 * 
 * Stream: Sequence of elements supporting functional-style operations
 * 
 * Key characteristics:
 * - Not a data structure (doesn't store elements)
 * - Source: Collections, arrays, I/O channels
 * - Functional: Operations don't modify source
 * - Lazy: Intermediate operations are lazy
 * - Possibly unbounded: Can work with infinite streams
 * - Consumable: Can only be consumed once
 */
public class BasicStreams {
    
    public static void main(String[] args) {
        System.out.println("=== Basic Streams Examples ===\n");
        
        demonstrateStreamCreation();
        demonstrateBasicOperations();
        demonstrateStreamCharacteristics();
        demonstrateInfiniteStreams();
    }
    
    private static void demonstrateStreamCreation() {
        System.out.println("--- Stream Creation ---");
        
        // From Collection
        List<String> list = Arrays.asList("Apple", "Banana", "Cherry");
        Stream<String> stream1 = list.stream();
        System.out.println("Stream from list: " + stream1.count() + " elements");
        
        // From Array
        String[] array = {"One", "Two", "Three"};
        Stream<String> stream2 = Arrays.stream(array);
        System.out.println("Stream from array: " + stream2.count() + " elements");
        
        // Using Stream.of()
        Stream<String> stream3 = Stream.of("A", "B", "C");
        System.out.println("Stream.of(): " + stream3.count() + " elements");
        
        // Empty stream
        Stream<String> emptyStream = Stream.empty();
        System.out.println("Empty stream: " + emptyStream.count() + " elements");
        
        // Stream builder
        Stream<String> builtStream = Stream.<String>builder()
            .add("First")
            .add("Second")
            .add("Third")
            .build();
        System.out.println("Built stream: " + builtStream.count() + " elements");
        
        // Primitive streams
        IntStream intStream = IntStream.of(1, 2, 3, 4, 5);
        System.out.println("IntStream sum: " + intStream.sum());
        
        LongStream longStream = LongStream.range(1, 6);
        System.out.println("LongStream range count: " + longStream.count());
        
        DoubleStream doubleStream = DoubleStream.of(1.1, 2.2, 3.3);
        System.out.println("DoubleStream average: " + doubleStream.average().orElse(0));
        
        System.out.println();
    }
    
    private static void demonstrateBasicOperations() {
        System.out.println("--- Basic Stream Operations ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Filter even numbers
        List<Integer> evens = numbers.stream()
            .filter(n -> n % 2 == 0)
            .collect(Collectors.toList());
        System.out.println("Even numbers: " + evens);
        
        // Map (transform)
        List<Integer> squares = numbers.stream()
            .map(n -> n * n)
            .collect(Collectors.toList());
        System.out.println("Squares: " + squares);
        
        // ForEach
        System.out.print("Numbers: ");
        numbers.stream().forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        // Count
        long count = numbers.stream().count();
        System.out.println("Count: " + count);
        
        // Sum (for IntStream)
        int sum = numbers.stream()
            .mapToInt(Integer::intValue)
            .sum();
        System.out.println("Sum: " + sum);
        
        System.out.println();
    }
    
    private static void demonstrateStreamCharacteristics() {
        System.out.println("--- Stream Characteristics ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie", "David");
        
        // Stream is consumable (can only be used once)
        Stream<String> stream = names.stream();
        stream.forEach(System.out::println);
        // stream.forEach(System.out::println); // ERROR: Stream already consumed
        
        // Create new stream for each operation
        System.out.println("Count: " + names.stream().count());
        System.out.println("First: " + names.stream().findFirst().orElse("None"));
        
        // Stream doesn't modify source
        System.out.println("Original list unchanged: " + names);
        
        // Lazy evaluation
        Stream<String> lazyStream = names.stream()
            .filter(s -> {
                System.out.println("Filtering: " + s);
                return s.length() > 3;
            })
            .map(s -> {
                System.out.println("Mapping: " + s);
                return s.toUpperCase();
            });
        
        System.out.println("Stream created but not executed yet");
        System.out.println("Now executing terminal operation:");
        lazyStream.forEach(System.out::println);
        
        System.out.println();
    }
    
    private static void demonstrateInfiniteStreams() {
        System.out.println("--- Infinite Streams ---");
        
        // Generate infinite stream
        Stream<Integer> infinite = Stream.iterate(0, n -> n + 2);
        List<Integer> first10 = infinite.limit(10).collect(Collectors.toList());
        System.out.println("First 10 even numbers: " + first10);
        
        // Generate with supplier
        Stream<Double> random = Stream.generate(Math::random);
        List<Double> randomNumbers = random.limit(5).collect(Collectors.toList());
        System.out.println("5 random numbers: " + randomNumbers);
        
        // Fibonacci sequence
        Stream.iterate(new int[]{0, 1}, fib -> new int[]{fib[1], fib[0] + fib[1]})
            .limit(10)
            .map(fib -> fib[0])
            .forEach(n -> System.out.print(n + " "));
        System.out.println();
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Streams are sequences of elements for functional operations
 * 2. Created from collections, arrays, or using factory methods
 * 3. Intermediate operations are lazy (not executed until terminal operation)
 * 4. Terminal operations are eager (execute immediately)
 * 5. Streams are consumable (can only be used once)
 * 6. Streams don't modify source collection
 * 7. Can work with infinite streams (with limit)
 * 8. Primitive streams (IntStream, LongStream, DoubleStream) for performance
 * 9. Stream pipeline: source -> intermediate ops -> terminal op
 * 10. More declarative and readable than imperative loops
 */

