import java.util.*;
import java.util.function.*;

/**
 * Demonstrates Functional Interfaces in Java
 * 
 * Functional Interface: Interface with exactly one abstract method
 * 
 * Built-in functional interfaces in java.util.function:
 * - Predicate<T>: Test condition (boolean result)
 * - Function<T,R>: Transform input to output
 * - Consumer<T>: Accept input, no return
 * - Supplier<T>: Provide value, no input
 * - BiFunction<T,U,R>: Two inputs, one output
 * - UnaryOperator<T>: Function where input and output are same type
 * - BinaryOperator<T>: BiFunction where all types are same
 * And many more...
 */
public class FunctionalInterfaces {
    
    public static void main(String[] args) {
        System.out.println("=== Functional Interfaces Examples ===\n");
        
        demonstratePredicate();
        demonstrateFunction();
        demonstrateConsumer();
        demonstrateSupplier();
        demonstrateBiFunction();
        demonstrateUnaryOperator();
        demonstrateBinaryOperator();
        demonstrateChaining();
        demonstrateCustomFunctionalInterface();
    }
    
    private static void demonstratePredicate() {
        System.out.println("--- Predicate<T> (Test Condition) ---");
        
        Predicate<Integer> isEven = x -> x % 2 == 0;
        Predicate<Integer> isPositive = x -> x > 0;
        
        System.out.println("Is 4 even? " + isEven.test(4));
        System.out.println("Is 5 even? " + isEven.test(5));
        
        // Chaining predicates
        Predicate<Integer> isEvenAndPositive = isEven.and(isPositive);
        System.out.println("Is 4 even and positive? " + isEvenAndPositive.test(4));
        System.out.println("Is -2 even and positive? " + isEvenAndPositive.test(-2));
        
        // Negate
        Predicate<Integer> isOdd = isEven.negate();
        System.out.println("Is 5 odd? " + isOdd.test(5));
        
        // Or
        Predicate<Integer> isEvenOrPositive = isEven.or(isPositive);
        System.out.println("Is -3 even or positive? " + isEvenOrPositive.test(-3));
        
        // With collections
        List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
        numbers.removeIf(n -> n % 2 != 0); // Remove odds
        System.out.println("Even numbers: " + numbers);
        
        System.out.println();
    }
    
    private static void demonstrateFunction() {
        System.out.println("--- Function<T,R> (Transform) ---");
        
        Function<String, Integer> length = s -> s.length();
        System.out.println("Length of 'Hello': " + length.apply("Hello"));
        
        Function<Integer, Integer> square = x -> x * x;
        System.out.println("Square of 5: " + square.apply(5));
        
        // Chaining functions
        Function<String, String> toUpper = s -> s.toUpperCase();
        Function<String, String> addExclamation = s -> s + "!";
        Function<String, String> process = toUpper.andThen(addExclamation);
        System.out.println("Process 'hello': " + process.apply("hello"));
        
        // Compose (reverse order)
        Function<Integer, Integer> multiply2 = x -> x * 2;
        Function<Integer, Integer> add3 = x -> x + 3;
        Function<Integer, Integer> composed = multiply2.compose(add3); // add3 then multiply2
        System.out.println("Compose (add3 then multiply2) of 5: " + composed.apply(5));
        
        System.out.println();
    }
    
    private static void demonstrateConsumer() {
        System.out.println("--- Consumer<T> (Accept, No Return) ---");
        
        Consumer<String> printer = s -> System.out.println("Printing: " + s);
        printer.accept("Hello");
        printer.accept("World");
        
        // Chaining consumers
        Consumer<String> upper = s -> System.out.print(s.toUpperCase() + " ");
        Consumer<String> lower = s -> System.out.print(s.toLowerCase() + " ");
        Consumer<String> both = upper.andThen(lower);
        both.accept("Hello");
        System.out.println();
        
        // With collections
        List<String> names = Arrays.asList("Alice", "Bob", "Charlie");
        names.forEach(name -> System.out.println("Name: " + name));
        
        System.out.println();
    }
    
    private static void demonstrateSupplier() {
        System.out.println("--- Supplier<T> (Provide Value) ---");
        
        Supplier<String> greeting = () -> "Hello, World!";
        System.out.println(greeting.get());
        
        Supplier<Double> random = () -> Math.random();
        System.out.println("Random 1: " + random.get());
        System.out.println("Random 2: " + random.get());
        
        Supplier<List<String>> listSupplier = () -> new ArrayList<>();
        List<String> list = listSupplier.get();
        list.add("Item");
        System.out.println("List from supplier: " + list);
        
        // Lazy evaluation
        Supplier<String> expensive = () -> {
            System.out.println("Computing expensive operation...");
            return "Expensive result";
        };
        // Not computed until get() is called
        System.out.println("Supplier created, but not called yet");
        System.out.println("Now calling: " + expensive.get());
        
        System.out.println();
    }
    
    private static void demonstrateBiFunction() {
        System.out.println("--- BiFunction<T,U,R> (Two Inputs, One Output) ---");
        
        BiFunction<Integer, Integer, Integer> add = (a, b) -> a + b;
        System.out.println("Add 5 and 3: " + add.apply(5, 3));
        
        BiFunction<String, String, String> concat = (s1, s2) -> s1 + " " + s2;
        System.out.println("Concat 'Hello' and 'World': " + concat.apply("Hello", "World"));
        
        BiFunction<String, Integer, String> repeat = (s, n) -> {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < n; i++) {
                sb.append(s);
            }
            return sb.toString();
        };
        System.out.println("Repeat 'Hi' 3 times: " + repeat.apply("Hi", 3));
        
        System.out.println();
    }
    
    private static void demonstrateUnaryOperator() {
        System.out.println("--- UnaryOperator<T> (Function with Same Input/Output Type) ---");
        
        UnaryOperator<Integer> square = x -> x * x;
        System.out.println("Square of 5: " + square.apply(5));
        
        UnaryOperator<String> toUpper = s -> s.toUpperCase();
        System.out.println("To upper 'hello': " + toUpper.apply("hello"));
        
        // Identity function
        UnaryOperator<Integer> identity = UnaryOperator.identity();
        System.out.println("Identity of 10: " + identity.apply(10));
        
        System.out.println();
    }
    
    private static void demonstrateBinaryOperator() {
        System.out.println("--- BinaryOperator<T> (BiFunction with Same Types) ---");
        
        BinaryOperator<Integer> add = (a, b) -> a + b;
        System.out.println("Add 5 and 3: " + add.apply(5, 3));
        
        BinaryOperator<Integer> max = BinaryOperator.maxBy(Integer::compare);
        System.out.println("Max of 5 and 3: " + max.apply(5, 3));
        
        BinaryOperator<Integer> min = BinaryOperator.minBy(Integer::compare);
        System.out.println("Min of 5 and 3: " + min.apply(5, 3));
        
        System.out.println();
    }
    
    private static void demonstrateChaining() {
        System.out.println("--- Chaining Functional Interfaces ---");
        
        Function<Integer, Integer> add1 = x -> x + 1;
        Function<Integer, Integer> multiply2 = x -> x * 2;
        Function<Integer, Integer> square = x -> x * x;
        
        // Chain: add1 -> multiply2 -> square
        Function<Integer, Integer> chain = add1.andThen(multiply2).andThen(square);
        System.out.println("Chain (5+1)*2^2 = " + chain.apply(5));
        
        // Compose (reverse order)
        Function<Integer, Integer> composed = square.compose(multiply2).compose(add1);
        System.out.println("Compose (5+1)*2^2 = " + composed.apply(5));
        
        System.out.println();
    }
    
    private static void demonstrateCustomFunctionalInterface() {
        System.out.println("--- Custom Functional Interface ---");
        
        Calculator add = (a, b) -> a + b;
        Calculator multiply = (a, b) -> a * b;
        
        System.out.println("Add 5 and 3: " + add.calculate(5, 3));
        System.out.println("Multiply 5 and 3: " + multiply.calculate(5, 3));
        
        System.out.println();
    }
}

/**
 * Custom functional interface
 */
@FunctionalInterface
interface Calculator {
    int calculate(int a, int b);
    
    // Can have default methods
    default int add(int a, int b) {
        return a + b;
    }
    
    // Can have static methods
    static Calculator getAdder() {
        return (a, b) -> a + b;
    }
}

/**
 * Key Points:
 * 
 * Built-in Functional Interfaces:
 * - Predicate<T>: boolean test(T t)
 * - Function<T,R>: R apply(T t)
 * - Consumer<T>: void accept(T t)
 * - Supplier<T>: T get()
 * - BiFunction<T,U,R>: R apply(T t, U u)
 * - UnaryOperator<T>: T apply(T t)
 * - BinaryOperator<T>: T apply(T t1, T t2)
 * 
 * Primitive Specializations:
 * - IntPredicate, LongPredicate, DoublePredicate
 * - IntFunction, LongFunction, DoubleFunction
 * - IntConsumer, LongConsumer, DoubleConsumer
 * - IntSupplier, LongSupplier, DoubleSupplier
 * 
 * Two-parameter variants:
 * - BiPredicate<T,U>
 * - BiConsumer<T,U>
 * 
 * Best Practices:
 * - Use built-in interfaces when possible
 * - Use primitive specializations for performance
 * - Chain operations for complex transformations
 * - Use @FunctionalInterface annotation
 */

