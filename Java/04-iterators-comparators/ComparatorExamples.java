import java.util.*;

/**
 * Demonstrates Comparator in Java
 * 
 * Comparator: External comparison logic for sorting objects
 * 
 * Use cases:
 * - When you can't modify the class
 * - Multiple sorting criteria
 * - Custom sorting logic
 * - Functional interface (Java 8+) - can use lambdas
 * 
 * Key methods:
 * - compare(T o1, T o2): Compare two objects
 * - thenComparing(): Chain multiple comparators
 * - comparing(): Create comparator from function
 */
public class ComparatorExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Comparator Examples ===\n");
        
        demonstrateBasicComparator();
        demonstrateMultipleComparators();
        demonstrateLambdaComparators();
        demonstrateMethodReferences();
        demonstrateChainingComparators();
        demonstrateNullHandling();
    }
    
    private static void demonstrateBasicComparator() {
        System.out.println("--- Basic Comparator ---");
        
        List<String> names = new ArrayList<>(Arrays.asList("Charlie", "Alice", "Bob", "David"));
        System.out.println("Original: " + names);
        
        // Sort using Comparator
        Collections.sort(names, new StringLengthComparator());
        System.out.println("Sorted by length: " + names);
        
        // Sort in reverse order
        Collections.sort(names, new StringLengthComparator().reversed());
        System.out.println("Sorted by length (descending): " + names);
        
        // Reset and sort alphabetically
        names = new ArrayList<>(Arrays.asList("Charlie", "Alice", "Bob", "David"));
        Collections.sort(names, Comparator.naturalOrder());
        System.out.println("Sorted alphabetically: " + names);
        
        System.out.println();
    }
    
    private static void demonstrateMultipleComparators() {
        System.out.println("--- Multiple Comparators for Same Class ---");
        
        List<Person> people = new ArrayList<>();
        people.add(new Person("Alice", 30, 50000));
        people.add(new Person("Bob", 25, 60000));
        people.add(new Person("Charlie", 30, 55000));
        people.add(new Person("David", 25, 55000));
        
        System.out.println("Original: " + people);
        
        // Sort by age
        Collections.sort(people, new AgeComparator());
        System.out.println("Sorted by age: " + people);
        
        // Sort by salary
        Collections.sort(people, new SalaryComparator());
        System.out.println("Sorted by salary: " + people);
        
        // Sort by name
        Collections.sort(people, new NameComparator());
        System.out.println("Sorted by name: " + people);
        
        System.out.println();
    }
    
    private static void demonstrateLambdaComparators() {
        System.out.println("--- Lambda Comparators (Java 8+) ---");
        
        List<Person> people = new ArrayList<>();
        people.add(new Person("Alice", 30, 50000));
        people.add(new Person("Bob", 25, 60000));
        people.add(new Person("Charlie", 35, 55000));
        
        // Lambda expression for comparator
        people.sort((p1, p2) -> Integer.compare(p1.getAge(), p2.getAge()));
        System.out.println("Sorted by age (lambda): " + people);
        
        // Lambda with method reference
        people.sort(Comparator.comparing(Person::getSalary));
        System.out.println("Sorted by salary (method reference): " + people);
        
        // Reverse order with lambda
        people.sort((p1, p2) -> p2.getName().compareTo(p1.getName()));
        System.out.println("Sorted by name (descending, lambda): " + people);
        
        System.out.println();
    }
    
    private static void demonstrateMethodReferences() {
        System.out.println("--- Comparator.comparing() with Method References ---");
        
        List<Person> people = new ArrayList<>();
        people.add(new Person("Alice", 30, 50000));
        people.add(new Person("Bob", 25, 60000));
        people.add(new Person("Charlie", 35, 55000));
        
        // Using Comparator.comparing() with method reference
        people.sort(Comparator.comparing(Person::getName));
        System.out.println("Sorted by name: " + people);
        
        people.sort(Comparator.comparing(Person::getAge));
        System.out.println("Sorted by age: " + people);
        
        people.sort(Comparator.comparing(Person::getSalary).reversed());
        System.out.println("Sorted by salary (descending): " + people);
        
        // Comparing by multiple fields
        people.sort(Comparator.comparing(Person::getAge)
                   .thenComparing(Person::getName));
        System.out.println("Sorted by age, then name: " + people);
        
        System.out.println();
    }
    
    private static void demonstrateChainingComparators() {
        System.out.println("--- Chaining Comparators ---");
        
        List<Person> people = new ArrayList<>();
        people.add(new Person("Alice", 30, 50000));
        people.add(new Person("Bob", 25, 60000));
        people.add(new Person("Charlie", 30, 55000));
        people.add(new Person("David", 30, 50000));
        
        // Chain multiple comparators
        Comparator<Person> comparator = Comparator
            .comparing(Person::getAge)        // First by age
            .thenComparing(Person::getSalary)  // Then by salary
            .thenComparing(Person::getName);   // Finally by name
        
        people.sort(comparator);
        System.out.println("Sorted by age, salary, name: " + people);
        
        // Mixed ascending and descending
        people.sort(Comparator
            .comparing(Person::getAge)
            .thenComparing(Comparator.comparing(Person::getSalary).reversed())
            .thenComparing(Person::getName));
        System.out.println("Sorted by age, salary (desc), name: " + people);
        
        System.out.println();
    }
    
    private static void demonstrateNullHandling() {
        System.out.println("--- Null Handling in Comparators ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("Apple", null, "Banana", null, "Cherry"));
        
        // Comparator that handles nulls
        Comparator<String> nullsFirst = Comparator.nullsFirst(String::compareTo);
        list.sort(nullsFirst);
        System.out.println("Nulls first: " + list);
        
        // Nulls last
        list = new ArrayList<>(Arrays.asList("Apple", null, "Banana", null, "Cherry"));
        Comparator<String> nullsLast = Comparator.nullsLast(String::compareTo);
        list.sort(nullsLast);
        System.out.println("Nulls last: " + list);
        
        System.out.println();
    }
}

/**
 * Person class for comparison examples
 */
class Person {
    private String name;
    private int age;
    private int salary;
    
    public Person(String name, int age, int salary) {
        this.name = name;
        this.age = age;
        this.salary = salary;
    }
    
    public String getName() { return name; }
    public int getAge() { return age; }
    public int getSalary() { return salary; }
    
    @Override
    public String toString() {
        return name + "(" + age + ", $" + salary + ")";
    }
}

/**
 * Comparator implementations
 */
class StringLengthComparator implements Comparator<String> {
    @Override
    public int compare(String s1, String s2) {
        return Integer.compare(s1.length(), s2.length());
    }
}

class AgeComparator implements Comparator<Person> {
    @Override
    public int compare(Person p1, Person p2) {
        return Integer.compare(p1.getAge(), p2.getAge());
    }
}

class SalaryComparator implements Comparator<Person> {
    @Override
    public int compare(Person p1, Person p2) {
        return Integer.compare(p1.getSalary(), p2.getSalary());
    }
}

class NameComparator implements Comparator<Person> {
    @Override
    public int compare(Person p1, Person p2) {
        return p1.getName().compareTo(p2.getName());
    }
}

/**
 * Key Points:
 * 
 * 1. Comparator provides external comparison logic
 * 2. Use when you can't modify the class or need multiple orderings
 * 3. compare() returns: negative (o1 < o2), zero (o1 == o2), positive (o1 > o2)
 * 4. Functional interface - can use lambda expressions (Java 8+)
 * 5. Comparator.comparing() creates comparator from function
 * 6. thenComparing() chains multiple comparators
 * 7. reversed() creates reverse-order comparator
 * 8. nullsFirst() and nullsLast() handle null values
 * 9. Can be used with Collections.sort(), List.sort(), TreeSet, TreeMap
 * 10. More flexible than Comparable (multiple orderings possible)
 */

