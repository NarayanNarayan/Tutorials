import java.util.*;

/**
 * Demonstrates Comparable interface in Java
 * 
 * Comparable: Natural ordering for objects
 * 
 * Use cases:
 * - Define natural/default ordering for a class
 * - Used by Collections.sort(), TreeSet, TreeMap
 * - Single ordering per class
 * 
 * Key method:
 * - compareTo(T o): Compare this object with another
 * 
 * Returns:
 * - Negative: this < o
 * - Zero: this == o
 * - Positive: this > o
 */
public class ComparableExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Comparable Examples ===\n");
        
        demonstrateBasicComparable();
        demonstrateSortingWithComparable();
        demonstrateTreeSetWithComparable();
        demonstrateTreeMapWithComparable();
        demonstrateComplexComparable();
    }
    
    private static void demonstrateBasicComparable() {
        System.out.println("--- Basic Comparable Implementation ---");
        
        Student s1 = new Student("Alice", 20, 85.5);
        Student s2 = new Student("Bob", 19, 90.0);
        Student s3 = new Student("Charlie", 21, 80.0);
        
        // Compare students
        System.out.println("s1.compareTo(s2): " + s1.compareTo(s2));
        System.out.println("s2.compareTo(s3): " + s2.compareTo(s3));
        System.out.println("s1.compareTo(s1): " + s1.compareTo(s1));
        
        // Determine relationship
        if (s1.compareTo(s2) < 0) {
            System.out.println("s1 comes before s2");
        } else if (s1.compareTo(s2) > 0) {
            System.out.println("s1 comes after s2");
        } else {
            System.out.println("s1 equals s2");
        }
        
        System.out.println();
    }
    
    private static void demonstrateSortingWithComparable() {
        System.out.println("--- Sorting with Comparable ---");
        
        List<Student> students = new ArrayList<>();
        students.add(new Student("David", 22, 75.0));
        students.add(new Student("Alice", 20, 85.5));
        students.add(new Student("Bob", 19, 90.0));
        students.add(new Student("Charlie", 21, 80.0));
        
        System.out.println("Original: " + students);
        
        // Sort using natural ordering (Comparable)
        Collections.sort(students);
        System.out.println("Sorted (by name): " + students);
        
        // Using List.sort() (Java 8+)
        students.sort(null); // null means use natural ordering
        System.out.println("Sorted again: " + students);
        
        System.out.println();
    }
    
    private static void demonstrateTreeSetWithComparable() {
        System.out.println("--- TreeSet with Comparable ---");
        
        // TreeSet uses Comparable for ordering
        Set<Student> studentSet = new TreeSet<>();
        studentSet.add(new Student("David", 22, 75.0));
        studentSet.add(new Student("Alice", 20, 85.5));
        studentSet.add(new Student("Bob", 19, 90.0));
        studentSet.add(new Student("Charlie", 21, 80.0));
        
        System.out.println("TreeSet (automatically sorted): " + studentSet);
        System.out.println("Note: Elements are automatically sorted by name");
        
        System.out.println();
    }
    
    private static void demonstrateTreeMapWithComparable() {
        System.out.println("--- TreeMap with Comparable Keys ---");
        
        // TreeMap uses Comparable for key ordering
        Map<Student, Integer> studentMap = new TreeMap<>();
        studentMap.put(new Student("David", 22, 75.0), 1);
        studentMap.put(new Student("Alice", 20, 85.5), 2);
        studentMap.put(new Student("Bob", 19, 90.0), 3);
        studentMap.put(new Student("Charlie", 21, 80.0), 4);
        
        System.out.println("TreeMap (keys automatically sorted): " + studentMap);
        
        System.out.println();
    }
    
    private static void demonstrateComplexComparable() {
        System.out.println("--- Complex Comparable Implementation ---");
        
        List<Product> products = new ArrayList<>();
        products.add(new Product("Laptop", 999.99, 5));
        products.add(new Product("Mouse", 29.99, 10));
        products.add(new Product("Keyboard", 79.99, 8));
        products.add(new Product("Monitor", 299.99, 3));
        
        System.out.println("Original: " + products);
        
        // Sort using natural ordering (by price)
        Collections.sort(products);
        System.out.println("Sorted by price: " + products);
        
        // Demonstrate with different criteria
        System.out.println("\nNote: Comparable provides ONE natural ordering");
        System.out.println("For multiple orderings, use Comparator");
        
        System.out.println();
    }
}

/**
 * Student class implementing Comparable
 * Natural ordering: by name (alphabetically)
 */
class Student implements Comparable<Student> {
    private String name;
    private int age;
    private double gpa;
    
    public Student(String name, int age, double gpa) {
        this.name = name;
        this.age = age;
        this.gpa = gpa;
    }
    
    public String getName() { return name; }
    public int getAge() { return age; }
    public double getGpa() { return gpa; }
    
    /**
     * Compare this student with another student
     * Natural ordering: by name (alphabetically)
     */
    @Override
    public int compareTo(Student other) {
        return this.name.compareTo(other.name);
    }
    
    @Override
    public String toString() {
        return name + "(" + age + ", " + gpa + ")";
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        Student student = (Student) obj;
        return age == student.age &&
               Double.compare(student.gpa, gpa) == 0 &&
               Objects.equals(name, student.name);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(name, age, gpa);
    }
}

/**
 * Product class with complex comparison
 * Natural ordering: by price (ascending)
 */
class Product implements Comparable<Product> {
    private String name;
    private double price;
    private int stock;
    
    public Product(String name, double price, int stock) {
        this.name = name;
        this.price = price;
        this.stock = stock;
    }
    
    public String getName() { return name; }
    public double getPrice() { return price; }
    public int getStock() { return stock; }
    
    /**
     * Compare by price (natural ordering)
     * If prices are equal, compare by name
     */
    @Override
    public int compareTo(Product other) {
        int priceComparison = Double.compare(this.price, other.price);
        if (priceComparison != 0) {
            return priceComparison;
        }
        // If prices are equal, compare by name
        return this.name.compareTo(other.name);
    }
    
    @Override
    public String toString() {
        return name + "($" + price + ", stock: " + stock + ")";
    }
}

/**
 * Example: Built-in Comparable classes
 */
class BuiltInComparableExamples {
    public static void main(String[] args) {
        // String implements Comparable
        List<String> strings = Arrays.asList("Charlie", "Alice", "Bob");
        Collections.sort(strings);
        System.out.println("Sorted strings: " + strings);
        
        // Integer implements Comparable
        List<Integer> numbers = Arrays.asList(5, 2, 8, 1, 9);
        Collections.sort(numbers);
        System.out.println("Sorted numbers: " + numbers);
        
        // Date implements Comparable
        List<Date> dates = new ArrayList<>();
        dates.add(new Date(System.currentTimeMillis() - 86400000)); // Yesterday
        dates.add(new Date()); // Today
        dates.add(new Date(System.currentTimeMillis() + 86400000)); // Tomorrow
        Collections.sort(dates);
        System.out.println("Sorted dates: " + dates);
    }
}

/**
 * Key Points:
 * 
 * 1. Comparable defines natural/default ordering for a class
 * 2. Implemented by the class itself
 * 3. compareTo() method compares this object with another
 * 4. Returns: negative (<), zero (==), positive (>)
 * 5. Used by Collections.sort(), TreeSet, TreeMap
 * 6. Only ONE natural ordering per class
 * 7. Must be consistent with equals() (recommended)
 * 8. Built-in classes: String, Integer, Date, etc.
 * 9. For multiple orderings, use Comparator instead
 * 10. compareTo() should handle null (or throw NullPointerException)
 * 
 * Best Practices:
 * - Make compareTo() consistent with equals()
 * - Handle null values appropriately
 * - Use Double.compare(), Integer.compare() for numeric comparisons
 * - Consider multiple fields for tie-breaking
 */

