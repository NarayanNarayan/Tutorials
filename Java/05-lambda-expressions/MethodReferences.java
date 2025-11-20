import java.util.*;
import java.util.function.*;

/**
 * Demonstrates Method References in Java
 * 
 * Method Reference: Shorthand for lambda expressions that just call a method
 * 
 * Types:
 * 1. Static method reference: ClassName::staticMethod
 * 2. Instance method reference: instance::instanceMethod
 * 3. Constructor reference: ClassName::new
 * 4. Arbitrary object method reference: ClassName::instanceMethod
 * 
 * Syntax: ClassName::methodName or instance::methodName
 */
public class MethodReferences {
    
    public static void main(String[] args) {
        System.out.println("=== Method References Examples ===\n");
        
        demonstrateStaticMethodReference();
        demonstrateInstanceMethodReference();
        demonstrateConstructorReference();
        demonstrateArbitraryObjectMethodReference();
        demonstrateComparisonWithLambda();
    }
    
    private static void demonstrateStaticMethodReference() {
        System.out.println("--- Static Method Reference ---");
        
        // Lambda expression
        Function<String, Integer> lambda = s -> Integer.parseInt(s);
        
        // Method reference (equivalent)
        Function<String, Integer> methodRef = Integer::parseInt;
        
        System.out.println("Lambda: " + lambda.apply("123"));
        System.out.println("Method ref: " + methodRef.apply("456"));
        
        // Another example
        List<String> strings = Arrays.asList("1", "2", "3", "4", "5");
        List<Integer> numbers = new ArrayList<>();
        
        // Using method reference
        strings.forEach(s -> numbers.add(Integer.parseInt(s)));
        // Or: strings.forEach(s -> numbers.add(Integer.parseInt(s)));
        System.out.println("Numbers: " + numbers);
        
        // Static method with two parameters
        BiFunction<Integer, Integer, Integer> max = Math::max;
        System.out.println("Max of 5 and 3: " + max.apply(5, 3));
        
        System.out.println();
    }
    
    private static void demonstrateInstanceMethodReference() {
        System.out.println("--- Instance Method Reference ---");
        
        String prefix = "Hello, ";
        
        // Lambda expression
        Function<String, String> lambda = s -> prefix.concat(s);
        
        // Method reference (on specific instance)
        Function<String, String> methodRef = prefix::concat;
        
        System.out.println("Lambda: " + lambda.apply("Alice"));
        System.out.println("Method ref: " + methodRef.apply("Bob"));
        
        // Another example
        StringChecker checker = new StringChecker("test");
        Predicate<String> contains = checker::contains;
        System.out.println("Contains 'es'? " + contains.test("test"));
        
        // List operations
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        names.forEach(System.out::println); // System.out is an instance
        
        System.out.println();
    }
    
    private static void demonstrateConstructorReference() {
        System.out.println("--- Constructor Reference ---");
        
        // Lambda expression
        Supplier<List<String>> lambda = () -> new ArrayList<>();
        
        // Constructor reference (equivalent)
        Supplier<List<String>> constructorRef = ArrayList::new;
        
        List<String> list1 = lambda.get();
        List<String> list2 = constructorRef.get();
        
        list1.add("Item1");
        list2.add("Item2");
        
        System.out.println("Lambda list: " + list1);
        System.out.println("Constructor ref list: " + list2);
        
        // Constructor with parameters
        Function<String, Person> personCreator = Person::new;
        Person person = personCreator.apply("Alice");
        System.out.println("Created person: " + person);
        
        // BiFunction constructor
        BiFunction<String, Integer, Person> personCreator2 = Person::new;
        Person person2 = personCreator2.apply("Bob", 25);
        System.out.println("Created person: " + person2);
        
        System.out.println();
    }
    
    private static void demonstrateArbitraryObjectMethodReference() {
        System.out.println("--- Arbitrary Object Method Reference ---");
        
        List<String> strings = Arrays.asList("apple", "banana", "cherry");
        
        // Lambda expression
        List<String> upper1 = new ArrayList<>();
        strings.forEach(s -> upper1.add(s.toUpperCase()));
        
        // Method reference (on arbitrary object)
        List<String> upper2 = new ArrayList<>();
        // This doesn't work directly, but we can use map
        strings.stream().map(String::toUpperCase).forEach(upper2::add);
        
        System.out.println("Lambda: " + upper1);
        System.out.println("Method ref: " + upper2);
        
        // Sorting with method reference
        List<Person> people = Arrays.asList(
            new Person("Alice", 30),
            new Person("Bob", 25),
            new Person("Charlie", 35)
        );
        
        // Sort by name using method reference
        people.sort(Comparator.comparing(Person::getName));
        System.out.println("Sorted by name: " + people);
        
        // Sort by age
        people.sort(Comparator.comparing(Person::getAge));
        System.out.println("Sorted by age: " + people);
        
        System.out.println();
    }
    
    private static void demonstrateComparisonWithLambda() {
        System.out.println("--- Comparison: Lambda vs Method Reference ---");
        
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        
        // Lambda expression
        System.out.println("Using lambda:");
        names.forEach(name -> System.out.println(name));
        
        // Method reference (more concise)
        System.out.println("Using method reference:");
        names.forEach(System.out::println);
        
        // Both are equivalent, but method reference is more concise
        // when lambda just calls a method
        
        System.out.println();
    }
}

/**
 * Helper class for examples
 */
class StringChecker {
    private String value;
    
    public StringChecker(String value) {
        this.value = value;
    }
    
    public boolean contains(String substring) {
        return value.contains(substring);
    }
}

/**
 * Person class for examples
 */
class Person {
    private String name;
    private int age;
    
    // Constructor for method reference
    public Person(String name) {
        this.name = name;
        this.age = 0;
    }
    
    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }
    
    public String getName() {
        return name;
    }
    
    public int getAge() {
        return age;
    }
    
    @Override
    public String toString() {
        return name + "(" + age + ")";
    }
}

/**
 * Key Points:
 * 
 * 1. Method references are shorthand for lambdas that just call a method
 * 2. More concise and readable than equivalent lambda
 * 3. Four types:
 *    - Static: ClassName::staticMethod
 *    - Instance: instance::instanceMethod
 *    - Constructor: ClassName::new
 *    - Arbitrary: ClassName::instanceMethod
 * 
 * 4. Use when lambda just calls a method
 * 5. Cannot use when lambda has additional logic
 * 6. Compiler infers types from context
 * 7. Commonly used with streams and functional interfaces
 * 8. Improves code readability
 * 
 * When to use:
 * - Lambda: s -> s.toUpperCase()
 * - Method ref: String::toUpperCase (better)
 * 
 * - Lambda: x -> System.out.println(x)
 * - Method ref: System.out::println (better)
 * 
 * - Lambda: () -> new ArrayList<>()
 * - Method ref: ArrayList::new (better)
 */

