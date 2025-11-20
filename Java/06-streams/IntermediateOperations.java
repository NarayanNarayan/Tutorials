import java.util.*;
import java.util.stream.*;

/**
 * Demonstrates Intermediate Operations in Java Streams
 * 
 * Intermediate Operations: Transform stream, return new stream
 * Characteristics:
 * - Lazy: Not executed until terminal operation
 * - Can be chained
 * - Return Stream<T>
 */
public class IntermediateOperations {
    
    public static void main(String[] args) {
        System.out.println("=== Intermediate Operations Examples ===\n");
        
        demonstrateFilter();
        demonstrateMap();
        demonstrateFlatMap();
        demonstrateDistinct();
        demonstrateSorted();
        demonstrateLimitAndSkip();
        demonstratePeek();
        demonstrateTakeWhileAndDropWhile();
    }
    
    private static void demonstrateFilter() {
        System.out.println("--- filter() - Filter Elements ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Filter even numbers
        List<Integer> evens = numbers.stream()
            .filter(n -> n % 2 == 0)
            .collect(Collectors.toList());
        System.out.println("Even numbers: " + evens);
        
        // Filter by multiple conditions
        List<Integer> filtered = numbers.stream()
            .filter(n -> n > 3)
            .filter(n -> n < 8)
            .collect(Collectors.toList());
        System.out.println("Numbers between 3 and 8: " + filtered);
        
        System.out.println();
    }
    
    private static void demonstrateMap() {
        System.out.println("--- map() - Transform Elements ---");
        
        List<String> names = Arrays.asList("alice", "bob", "charlie");
        
        // Transform to uppercase
        List<String> upper = names.stream()
            .map(String::toUpperCase)
            .collect(Collectors.toList());
        System.out.println("Uppercase: " + upper);
        
        // Transform to lengths
        List<Integer> lengths = names.stream()
            .map(String::length)
            .collect(Collectors.toList());
        System.out.println("Lengths: " + lengths);
        
        // Complex transformation
        List<String> transformed = names.stream()
            .map(s -> s.substring(0, 1).toUpperCase() + s.substring(1))
            .collect(Collectors.toList());
        System.out.println("Capitalized: " + transformed);
        
        System.out.println();
    }
    
    private static void demonstrateFlatMap() {
        System.out.println("--- flatMap() - Flatten Nested Structures ---");
        
        List<List<String>> nested = Arrays.asList(
            Arrays.asList("A", "B"),
            Arrays.asList("C", "D"),
            Arrays.asList("E", "F")
        );
        
        // Flatten nested lists
        List<String> flat = nested.stream()
            .flatMap(List::stream)
            .collect(Collectors.toList());
        System.out.println("Flattened: " + flat);
        
        // Split strings and flatten
        List<String> words = Arrays.asList("Hello World", "Java Streams", "Flat Map");
        List<String> letters = words.stream()
            .flatMap(s -> Arrays.stream(s.split(" ")))
            .collect(Collectors.toList());
        System.out.println("Split and flattened: " + letters);
        
        // Map vs FlatMap
        List<String> mapped = words.stream()
            .map(s -> s.split(" "))
            .map(Arrays::toString)
            .collect(Collectors.toList());
        System.out.println("With map (arrays): " + mapped);
        
        System.out.println();
    }
    
    private static void demonstrateDistinct() {
        System.out.println("--- distinct() - Remove Duplicates ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 2, 3, 3, 3, 4, 5, 5);
        
        List<Integer> distinct = numbers.stream()
            .distinct()
            .collect(Collectors.toList());
        System.out.println("Distinct: " + distinct);
        
        // With objects (requires equals/hashCode)
        List<Person> people = Arrays.asList(
            new Person("Alice", 25),
            new Person("Bob", 30),
            new Person("Alice", 25),
            new Person("Charlie", 35)
        );
        
        List<Person> unique = people.stream()
            .distinct()
            .collect(Collectors.toList());
        System.out.println("Unique people: " + unique);
        
        System.out.println();
    }
    
    private static void demonstrateSorted() {
        System.out.println("--- sorted() - Sort Elements ---");
        
        List<Integer> numbers = Arrays.asList(5, 2, 8, 1, 9, 3);
        
        // Natural order
        List<Integer> sorted = numbers.stream()
            .sorted()
            .collect(Collectors.toList());
        System.out.println("Sorted: " + sorted);
        
        // Reverse order
        List<Integer> reversed = numbers.stream()
            .sorted(Comparator.reverseOrder())
            .collect(Collectors.toList());
        System.out.println("Reversed: " + reversed);
        
        // Custom comparator
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie", "David");
        List<String> byLength = names.stream()
            .sorted(Comparator.comparing(String::length))
            .collect(Collectors.toList());
        System.out.println("Sorted by length: " + byLength);
        
        System.out.println();
    }
    
    private static void demonstrateLimitAndSkip() {
        System.out.println("--- limit() and skip() ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // Limit
        List<Integer> first5 = numbers.stream()
            .limit(5)
            .collect(Collectors.toList());
        System.out.println("First 5: " + first5);
        
        // Skip
        List<Integer> skip3 = numbers.stream()
            .skip(3)
            .collect(Collectors.toList());
        System.out.println("Skip first 3: " + skip3);
        
        // Combined
        List<Integer> skip2Limit3 = numbers.stream()
            .skip(2)
            .limit(3)
            .collect(Collectors.toList());
        System.out.println("Skip 2, limit 3: " + skip2Limit3);
        
        System.out.println();
    }
    
    private static void demonstratePeek() {
        System.out.println("--- peek() - Debug/Inspect Elements ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        
        List<String> result = names.stream()
            .peek(s -> System.out.println("Before filter: " + s))
            .filter(s -> s.length() > 3)
            .peek(s -> System.out.println("After filter: " + s))
            .map(String::toUpperCase)
            .peek(s -> System.out.println("After map: " + s))
            .collect(Collectors.toList());
        
        System.out.println("Final result: " + result);
        System.out.println();
    }
    
    private static void demonstrateTakeWhileAndDropWhile() {
        System.out.println("--- takeWhile() and dropWhile() (Java 9+) ---");
        
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        
        // takeWhile - take elements while condition is true
        List<Integer> takeWhile = numbers.stream()
            .takeWhile(n -> n < 5)
            .collect(Collectors.toList());
        System.out.println("takeWhile (< 5): " + takeWhile);
        
        // dropWhile - drop elements while condition is true
        List<Integer> dropWhile = numbers.stream()
            .dropWhile(n -> n < 5)
            .collect(Collectors.toList());
        System.out.println("dropWhile (< 5): " + dropWhile);
        
        System.out.println();
    }
}

class Person {
    private String name;
    private int age;
    
    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        Person person = (Person) obj;
        return age == person.age && Objects.equals(name, person.name);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(name, age);
    }
    
    @Override
    public String toString() {
        return name + "(" + age + ")";
    }
}

/**
 * Key Points:
 * 
 * Intermediate Operations:
 * - filter(Predicate): Filter elements
 * - map(Function): Transform elements
 * - flatMap(Function): Flatten nested structures
 * - distinct(): Remove duplicates
 * - sorted(): Sort elements
 * - limit(long): Limit number of elements
 * - skip(long): Skip elements
 * - peek(Consumer): Debug/inspect (mainly for debugging)
 * - takeWhile(Predicate): Take while condition true (Java 9+)
 * - dropWhile(Predicate): Drop while condition true (Java 9+)
 * 
 * Characteristics:
 * - All are lazy (not executed until terminal operation)
 * - Can be chained
 * - Return Stream<T>
 * - Don't modify source
 */

