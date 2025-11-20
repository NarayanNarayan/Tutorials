import java.util.*;

/**
 * Demonstrates Set implementations in Java
 * 
 * Set: Collection that does not allow duplicates
 * 
 * Implementations:
 * - HashSet: Unordered, fastest, uses hashing
 * - LinkedHashSet: Maintains insertion order
 * - TreeSet: Sorted order, uses Red-Black tree
 */
public class SetExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Set Examples ===\n");
        
        demonstrateHashSet();
        demonstrateLinkedHashSet();
        demonstrateTreeSet();
        demonstrateSetOperations();
        demonstrateCustomObjectsInSet();
    }
    
    private static void demonstrateHashSet() {
        System.out.println("--- HashSet (Unordered) ---");
        
        Set<String> hashSet = new HashSet<>();
        
        // Add elements
        hashSet.add("Apple");
        hashSet.add("Banana");
        hashSet.add("Cherry");
        hashSet.add("Apple"); // Duplicate - will be ignored
        
        System.out.println("HashSet: " + hashSet);
        System.out.println("Size: " + hashSet.size()); // 3, not 4
        
        // Check contains
        System.out.println("Contains 'Banana': " + hashSet.contains("Banana"));
        
        // Remove
        hashSet.remove("Cherry");
        System.out.println("After remove: " + hashSet);
        
        // Add multiple elements
        hashSet.addAll(Arrays.asList("Date", "Elderberry", "Fig"));
        System.out.println("After addAll: " + hashSet);
        
        // Iterate
        System.out.print("Iteration: ");
        for (String fruit : hashSet) {
            System.out.print(fruit + " ");
        }
        System.out.println("\n");
    }
    
    private static void demonstrateLinkedHashSet() {
        System.out.println("--- LinkedHashSet (Maintains Insertion Order) ---");
        
        Set<String> linkedHashSet = new LinkedHashSet<>();
        
        // Add elements
        linkedHashSet.add("First");
        linkedHashSet.add("Second");
        linkedHashSet.add("Third");
        linkedHashSet.add("First"); // Duplicate
        
        System.out.println("LinkedHashSet: " + linkedHashSet);
        System.out.println("Note: Order is maintained");
        
        // Add more
        linkedHashSet.add("Fourth");
        linkedHashSet.add("Fifth");
        
        System.out.println("After adding more: " + linkedHashSet);
        System.out.println("Note: Still maintains insertion order\n");
    }
    
    private static void demonstrateTreeSet() {
        System.out.println("--- TreeSet (Sorted Order) ---");
        
        // Natural ordering (ascending)
        Set<Integer> treeSet = new TreeSet<>();
        treeSet.add(5);
        treeSet.add(2);
        treeSet.add(8);
        treeSet.add(1);
        treeSet.add(9);
        
        System.out.println("TreeSet (natural order): " + treeSet);
        
        // Custom ordering (descending)
        Set<Integer> descendingSet = new TreeSet<>(Collections.reverseOrder());
        descendingSet.addAll(treeSet);
        System.out.println("TreeSet (descending): " + descendingSet);
        
        // String TreeSet (alphabetical)
        Set<String> stringTreeSet = new TreeSet<>();
        stringTreeSet.add("Zebra");
        stringTreeSet.add("Apple");
        stringTreeSet.add("Banana");
        stringTreeSet.add("Cherry");
        
        System.out.println("String TreeSet (sorted): " + stringTreeSet);
        
        // TreeSet with custom comparator
        Set<String> lengthOrdered = new TreeSet<>(
            Comparator.comparing(String::length).thenComparing(String::compareTo)
        );
        lengthOrdered.add("Apple");
        lengthOrdered.add("Banana");
        lengthOrdered.add("Cherry");
        lengthOrdered.add("Date");
        
        System.out.println("TreeSet (by length): " + lengthOrdered);
        
        // First and last elements
        TreeSet<Integer> numbers = new TreeSet<>(Arrays.asList(10, 20, 30, 40, 50));
        System.out.println("First: " + numbers.first());
        System.out.println("Last: " + numbers.last());
        System.out.println("Head set (< 30): " + numbers.headSet(30));
        System.out.println("Tail set (>= 30): " + numbers.tailSet(30));
        System.out.println("Sub set (20-40): " + numbers.subSet(20, 40));
        
        System.out.println();
    }
    
    private static void demonstrateSetOperations() {
        System.out.println("--- Set Operations ---");
        
        Set<Integer> set1 = new HashSet<>(Arrays.asList(1, 2, 3, 4, 5));
        Set<Integer> set2 = new HashSet<>(Arrays.asList(4, 5, 6, 7, 8));
        
        System.out.println("Set 1: " + set1);
        System.out.println("Set 2: " + set2);
        
        // Union (all elements from both sets)
        Set<Integer> union = new HashSet<>(set1);
        union.addAll(set2);
        System.out.println("Union: " + union);
        
        // Intersection (common elements)
        Set<Integer> intersection = new HashSet<>(set1);
        intersection.retainAll(set2);
        System.out.println("Intersection: " + intersection);
        
        // Difference (elements in set1 but not in set2)
        Set<Integer> difference = new HashSet<>(set1);
        difference.removeAll(set2);
        System.out.println("Set1 - Set2: " + difference);
        
        // Check subset
        Set<Integer> subset = new HashSet<>(Arrays.asList(2, 3));
        System.out.println("Is {2, 3} subset of Set1? " + set1.containsAll(subset));
        
        // Check disjoint (no common elements)
        Set<Integer> disjoint = new HashSet<>(Arrays.asList(10, 11));
        System.out.println("Is {10, 11} disjoint from Set1? " + 
                         Collections.disjoint(set1, disjoint));
        
        System.out.println();
    }
    
    private static void demonstrateCustomObjectsInSet() {
        System.out.println("--- Custom Objects in Set ---");
        
        // Without equals/hashCode - duplicates allowed!
        Set<PersonWithoutEquals> badSet = new HashSet<>();
        badSet.add(new PersonWithoutEquals("John", 25));
        badSet.add(new PersonWithoutEquals("John", 25)); // Duplicate!
        System.out.println("Set without equals/hashCode: " + badSet.size() + " elements");
        
        // With equals/hashCode - duplicates prevented
        Set<Person> goodSet = new HashSet<>();
        goodSet.add(new Person("John", 25));
        goodSet.add(new Person("John", 25)); // Duplicate prevented
        goodSet.add(new Person("Jane", 30));
        System.out.println("Set with equals/hashCode: " + goodSet.size() + " elements");
        System.out.println("Elements: " + goodSet);
        
        // TreeSet requires Comparable or Comparator
        Set<Person> treeSet = new TreeSet<>(Comparator.comparing(Person::getName));
        treeSet.add(new Person("Charlie", 35));
        treeSet.add(new Person("Alice", 25));
        treeSet.add(new Person("Bob", 30));
        System.out.println("TreeSet (sorted by name): " + treeSet);
        
        System.out.println();
    }
}

/**
 * Person class without equals/hashCode - BAD for Set
 */
class PersonWithoutEquals {
    private String name;
    private int age;
    
    public PersonWithoutEquals(String name, int age) {
        this.name = name;
        this.age = age;
    }
    
    @Override
    public String toString() {
        return name + "(" + age + ")";
    }
}

/**
 * Person class with equals/hashCode - GOOD for Set
 */
class Person {
    private String name;
    private int age;
    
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
 * HashSet:
 * - Fastest operations: O(1) average
 * - No order guarantee
 * - Requires hashCode() and equals()
 * 
 * LinkedHashSet:
 * - Maintains insertion order
 * - Slightly slower than HashSet
 * - Requires hashCode() and equals()
 * 
 * TreeSet:
 * - Sorted order
 * - Slower operations: O(log n)
 * - Requires Comparable or Comparator
 * - No null elements allowed
 * 
 * Important:
 * - Always override equals() and hashCode() for custom objects in HashSet/LinkedHashSet
 * - Implement Comparable or provide Comparator for TreeSet
 * - Sets don't allow duplicates
 * - Sets don't have index-based access
 */

