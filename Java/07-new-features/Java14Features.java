/**
 * Demonstrates Java 14 Features
 * 
 * Major features:
 * - Records (preview)
 * - Pattern matching for instanceof (preview)
 * - Text blocks
 * - Switch expressions
 */
public class Java14Features {
    
    public static void main(String[] args) {
        System.out.println("=== Java 14 Features ===\n");
        
        demonstrateRecords();
        demonstratePatternMatching();
        demonstrateTextBlocks();
        demonstrateSwitchExpressions();
    }
    
    private static void demonstrateRecords() {
        System.out.println("--- Records (Preview in Java 14) ---");
        
        // Record is a compact class for data
        Person person = new Person("Alice", 30);
        System.out.println("Person: " + person);
        System.out.println("Name: " + person.name());
        System.out.println("Age: " + person.age());
        
        // Records are immutable
        Person person2 = new Person("Alice", 30);
        System.out.println("Equals: " + person.equals(person2));
        System.out.println("HashCode: " + person.hashCode());
        
        System.out.println();
    }
    
    private static void demonstratePatternMatching() {
        System.out.println("--- Pattern Matching for instanceof (Preview) ---");
        
        Object obj = "Hello";
        
        // Old way
        if (obj instanceof String) {
            String str = (String) obj;
            System.out.println("Length (old): " + str.length());
        }
        
        // New way (Java 14 preview)
        if (obj instanceof String str) {
            System.out.println("Length (new): " + str.length());
        }
        
        System.out.println();
    }
    
    private static void demonstrateTextBlocks() {
        System.out.println("--- Text Blocks ---");
        
        // Old way
        String oldWay = "Line 1\n" +
                       "Line 2\n" +
                       "Line 3";
        
        // Text block (Java 14)
        String textBlock = """
            Line 1
            Line 2
            Line 3
            """;
        
        System.out.println("Text block:\n" + textBlock);
        
        // JSON example
        String json = """
            {
                "name": "Alice",
                "age": 30
            }
            """;
        System.out.println("JSON:\n" + json);
        
        System.out.println();
    }
    
    private static void demonstrateSwitchExpressions() {
        System.out.println("--- Switch Expressions ---");
        
        int day = 3;
        
        // Switch expression (Java 14)
        String dayName = switch (day) {
            case 1 -> "Monday";
            case 2 -> "Tuesday";
            case 3 -> "Wednesday";
            case 4 -> "Thursday";
            case 5 -> "Friday";
            default -> "Weekend";
        };
        
        System.out.println("Day: " + dayName);
        
        // With yield (for complex cases)
        String result = switch (day) {
            case 1, 2, 3, 4, 5 -> {
                yield "Weekday";
            }
            default -> {
                yield "Weekend";
            }
        };
        
        System.out.println("Result: " + result);
        
        System.out.println();
    }
}

// Record (Java 14 preview, final in Java 16)
record Person(String name, int age) {
    // Can add methods
    public boolean isAdult() {
        return age >= 18;
    }
}

