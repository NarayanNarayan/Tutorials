import java.util.*;
import java.util.stream.*;
import java.time.*;
import java.time.format.DateTimeFormatter;

/**
 * Demonstrates Java 8 Features
 * 
 * Major features:
 * - Lambda expressions
 * - Streams API
 * - Optional
 * - Date/Time API (java.time)
 * - Default methods in interfaces
 * - Method references
 */
public class Java8Features {
    
    public static void main(String[] args) {
        System.out.println("=== Java 8 Features ===\n");
        
        demonstrateOptional();
        demonstrateDateTimeAPI();
        demonstrateDefaultMethods();
        demonstrateCompletableFuture();
    }
    
    private static void demonstrateOptional() {
        System.out.println("--- Optional<T> ---");
        
        // Create Optional
        Optional<String> empty = Optional.empty();
        Optional<String> present = Optional.of("Hello");
        Optional<String> nullable = Optional.ofNullable(null);
        
        System.out.println("Empty: " + empty.isPresent());
        System.out.println("Present: " + present.isPresent());
        System.out.println("Nullable: " + nullable.isPresent());
        
        // Get value
        System.out.println("Value: " + present.get());
        System.out.println("Or else: " + empty.orElse("Default"));
        System.out.println("Or else get: " + empty.orElseGet(() -> "Computed"));
        
        // Map and filter
        Optional<String> upper = present.map(String::toUpperCase);
        System.out.println("Upper: " + upper.get());
        
        Optional<String> filtered = present.filter(s -> s.length() > 3);
        System.out.println("Filtered: " + filtered.get());
        
        // If present
        present.ifPresent(s -> System.out.println("If present: " + s));
        
        System.out.println();
    }
    
    private static void demonstrateDateTimeAPI() {
        System.out.println("--- Date/Time API (java.time) ---");
        
        // LocalDate
        LocalDate date = LocalDate.now();
        System.out.println("Today: " + date);
        System.out.println("Year: " + date.getYear());
        System.out.println("Month: " + date.getMonth());
        
        // LocalTime
        LocalTime time = LocalTime.now();
        System.out.println("Time: " + time);
        
        // LocalDateTime
        LocalDateTime dateTime = LocalDateTime.now();
        System.out.println("DateTime: " + dateTime);
        
        // ZonedDateTime
        ZonedDateTime zoned = ZonedDateTime.now();
        System.out.println("Zoned: " + zoned);
        
        // Formatting
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
        System.out.println("Formatted: " + dateTime.format(formatter));
        
        // Duration
        Duration duration = Duration.ofHours(2);
        System.out.println("Duration: " + duration);
        
        // Period
        Period period = Period.ofDays(7);
        System.out.println("Period: " + period);
        
        System.out.println();
    }
    
    private static void demonstrateDefaultMethods() {
        System.out.println("--- Default Methods in Interfaces ---");
        
        Calculator calc = new BasicCalculator();
        System.out.println("Add: " + calc.add(5, 3));
        System.out.println("Multiply: " + calc.multiply(5, 3));
        System.out.println("Subtract: " + calc.subtract(5, 3));
        
        System.out.println();
    }
    
    private static void demonstrateCompletableFuture() {
        System.out.println("--- CompletableFuture (Async Programming) ---");
        
        CompletableFuture<String> future = CompletableFuture.supplyAsync(() -> {
            try {
                Thread.sleep(1000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
            return "Hello from future";
        });
        
        future.thenAccept(result -> System.out.println("Result: " + result));
        
        try {
            Thread.sleep(2000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        
        System.out.println();
    }
}

interface Calculator {
    int add(int a, int b);
    
    default int multiply(int a, int b) {
        return a * b;
    }
    
    default int subtract(int a, int b) {
        return a - b;
    }
}

class BasicCalculator implements Calculator {
    @Override
    public int add(int a, int b) {
        return a + b;
    }
}

