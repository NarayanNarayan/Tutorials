import java.util.*;

/**
 * Demonstrates Map implementations in Java
 * 
 * Map: Key-value pair collection
 * 
 * Implementations:
 * - HashMap: Unordered, fastest, allows one null key
 * - LinkedHashMap: Maintains insertion order
 * - TreeMap: Sorted by keys
 * - Hashtable: Thread-safe, legacy, no null keys/values
 */
public class MapExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Map Examples ===\n");
        
        demonstrateHashMap();
        demonstrateLinkedHashMap();
        demonstrateTreeMap();
        demonstrateHashtable();
        demonstrateMapOperations();
        demonstrateCustomObjectsAsKeys();
    }
    
    private static void demonstrateHashMap() {
        System.out.println("--- HashMap (Unordered) ---");
        
        Map<String, Integer> hashMap = new HashMap<>();
        
        // Put key-value pairs
        hashMap.put("Apple", 10);
        hashMap.put("Banana", 20);
        hashMap.put("Cherry", 30);
        hashMap.put("Apple", 15); // Overwrites previous value
        
        System.out.println("HashMap: " + hashMap);
        
        // Get value by key
        System.out.println("Value for 'Banana': " + hashMap.get("Banana"));
        System.out.println("Value for 'Grape': " + hashMap.get("Grape")); // null
        
        // Get with default
        System.out.println("Value for 'Grape' (default 0): " + 
                         hashMap.getOrDefault("Grape", 0));
        
        // Check contains
        System.out.println("Contains key 'Apple': " + hashMap.containsKey("Apple"));
        System.out.println("Contains value 20: " + hashMap.containsValue(20));
        
        // Remove
        hashMap.remove("Cherry");
        System.out.println("After remove: " + hashMap);
        
        // Null key (only one allowed)
        hashMap.put(null, 100);
        System.out.println("With null key: " + hashMap);
        
        // Null values (multiple allowed)
        hashMap.put("NullValue", null);
        System.out.println("With null value: " + hashMap);
        
        System.out.println();
    }
    
    private static void demonstrateLinkedHashMap() {
        System.out.println("--- LinkedHashMap (Maintains Insertion Order) ---");
        
        Map<String, String> linkedHashMap = new LinkedHashMap<>();
        
        linkedHashMap.put("First", "1");
        linkedHashMap.put("Second", "2");
        linkedHashMap.put("Third", "3");
        
        System.out.println("LinkedHashMap: " + linkedHashMap);
        System.out.println("Note: Order is maintained");
        
        // Access order mode (LRU cache)
        Map<String, String> accessOrder = new LinkedHashMap<>(16, 0.75f, true) {
            @Override
            protected boolean removeEldestEntry(Map.Entry<String, String> eldest) {
                return size() > 3; // Remove oldest when size > 3
            }
        };
        
        accessOrder.put("A", "1");
        accessOrder.put("B", "2");
        accessOrder.put("C", "3");
        accessOrder.get("A"); // Access A, moves it to end
        accessOrder.put("D", "4"); // B is removed (oldest)
        
        System.out.println("Access-ordered (LRU): " + accessOrder);
        System.out.println();
    }
    
    private static void demonstrateTreeMap() {
        System.out.println("--- TreeMap (Sorted by Keys) ---");
        
        // Natural ordering
        Map<String, Integer> treeMap = new TreeMap<>();
        treeMap.put("Zebra", 26);
        treeMap.put("Apple", 1);
        treeMap.put("Banana", 2);
        treeMap.put("Cherry", 3);
        
        System.out.println("TreeMap (natural order): " + treeMap);
        
        // Descending order
        Map<String, Integer> descending = new TreeMap<>(Collections.reverseOrder());
        descending.putAll(treeMap);
        System.out.println("TreeMap (descending): " + descending);
        
        // Custom comparator
        Map<String, Integer> lengthOrdered = new TreeMap<>(
            Comparator.comparing(String::length).thenComparing(String::compareTo)
        );
        lengthOrdered.put("Apple", 1);
        lengthOrdered.put("Banana", 2);
        lengthOrdered.put("Cherry", 3);
        lengthOrdered.put("Date", 4);
        
        System.out.println("TreeMap (by length): " + lengthOrdered);
        
        // NavigableMap methods
        TreeMap<Integer, String> numbers = new TreeMap<>();
        numbers.put(10, "Ten");
        numbers.put(20, "Twenty");
        numbers.put(30, "Thirty");
        numbers.put(40, "Forty");
        numbers.put(50, "Fifty");
        
        System.out.println("First key: " + numbers.firstKey());
        System.out.println("Last key: " + numbers.lastKey());
        System.out.println("Lower than 25: " + numbers.lowerKey(25));
        System.out.println("Higher than 25: " + numbers.higherKey(25));
        System.out.println("Floor of 25: " + numbers.floorKey(25));
        System.out.println("Ceiling of 25: " + numbers.ceilingKey(25));
        
        System.out.println("Head map (< 30): " + numbers.headMap(30));
        System.out.println("Tail map (>= 30): " + numbers.tailMap(30));
        System.out.println("Sub map (20-40): " + numbers.subMap(20, 40));
        
        System.out.println();
    }
    
    private static void demonstrateHashtable() {
        System.out.println("--- Hashtable (Legacy, Thread-safe) ---");
        
        Hashtable<String, Integer> hashtable = new Hashtable<>();
        
        hashtable.put("One", 1);
        hashtable.put("Two", 2);
        hashtable.put("Three", 3);
        
        System.out.println("Hashtable: " + hashtable);
        
        // Hashtable-specific methods
        System.out.println("Elements: " + hashtable.elements());
        System.out.println("Keys: " + hashtable.keys());
        
        // No null keys or values
        // hashtable.put(null, 0); // ERROR: NullPointerException
        // hashtable.put("Four", null); // ERROR: NullPointerException
        
        System.out.println("Note: Prefer HashMap or ConcurrentHashMap over Hashtable");
        System.out.println();
    }
    
    private static void demonstrateMapOperations() {
        System.out.println("--- Common Map Operations ---");
        
        Map<String, Integer> map = new HashMap<>();
        map.put("A", 1);
        map.put("B", 2);
        map.put("C", 3);
        
        // Iterate keys
        System.out.print("Keys: ");
        for (String key : map.keySet()) {
            System.out.print(key + " ");
        }
        System.out.println();
        
        // Iterate values
        System.out.print("Values: ");
        for (Integer value : map.values()) {
            System.out.print(value + " ");
        }
        System.out.println();
        
        // Iterate entries
        System.out.print("Entries: ");
        for (Map.Entry<String, Integer> entry : map.entrySet()) {
            System.out.print(entry.getKey() + "=" + entry.getValue() + " ");
        }
        System.out.println();
        
        // Put if absent
        map.putIfAbsent("D", 4);
        map.putIfAbsent("A", 10); // Won't overwrite
        System.out.println("After putIfAbsent: " + map);
        
        // Replace
        map.replace("B", 20);
        map.replace("C", 3, 30); // Replace only if current value is 3
        System.out.println("After replace: " + map);
        
        // Compute
        map.compute("A", (k, v) -> v != null ? v * 10 : 0);
        System.out.println("After compute: " + map);
        
        // Compute if absent
        map.computeIfAbsent("E", k -> 5);
        System.out.println("After computeIfAbsent: " + map);
        
        // Compute if present
        map.computeIfPresent("B", (k, v) -> v * 2);
        System.out.println("After computeIfPresent: " + map);
        
        // Merge
        map.merge("F", 6, (oldVal, newVal) -> oldVal + newVal);
        map.merge("A", 100, (oldVal, newVal) -> oldVal + newVal);
        System.out.println("After merge: " + map);
        
        // Remove if
        map.remove("B", 40); // Remove only if value is 40
        System.out.println("After remove: " + map);
        
        System.out.println();
    }
    
    private static void demonstrateCustomObjectsAsKeys() {
        System.out.println("--- Custom Objects as Keys ---");
        
        // Without equals/hashCode - BAD!
        Map<PersonWithoutEquals, String> badMap = new HashMap<>();
        PersonWithoutEquals p1 = new PersonWithoutEquals("John", 25);
        PersonWithoutEquals p2 = new PersonWithoutEquals("John", 25);
        badMap.put(p1, "First");
        badMap.put(p2, "Second"); // Different key (different object reference)
        System.out.println("Map without equals/hashCode: " + badMap.size() + " entries");
        
        // With equals/hashCode - GOOD!
        Map<Person, String> goodMap = new HashMap<>();
        Person person1 = new Person("John", 25);
        Person person2 = new Person("John", 25);
        goodMap.put(person1, "First");
        goodMap.put(person2, "Second"); // Same key, overwrites
        goodMap.put(new Person("Jane", 30), "Third");
        System.out.println("Map with equals/hashCode: " + goodMap.size() + " entries");
        System.out.println("Entries: " + goodMap);
        
        // TreeMap requires Comparable or Comparator
        Map<Person, String> treeMap = new TreeMap<>(Comparator.comparing(Person::getName));
        treeMap.put(new Person("Charlie", 35), "First");
        treeMap.put(new Person("Alice", 25), "Second");
        treeMap.put(new Person("Bob", 30), "Third");
        System.out.println("TreeMap (sorted by name): " + treeMap);
        
        System.out.println();
    }
}

/**
 * Person class without equals/hashCode - BAD for Map keys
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
 * Person class with equals/hashCode - GOOD for Map keys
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
 * HashMap:
 * - Fastest operations: O(1) average
 * - No order guarantee
 * - Allows one null key, multiple null values
 * - Requires hashCode() and equals() for keys
 * 
 * LinkedHashMap:
 * - Maintains insertion order
 * - Can maintain access order (LRU cache)
 * - Slightly slower than HashMap
 * 
 * TreeMap:
 * - Sorted by keys
 * - Slower operations: O(log n)
 * - Requires Comparable or Comparator for keys
 * - No null keys allowed
 * 
 * Hashtable:
 * - Thread-safe but slower
 * - Legacy class
 * - No null keys or values
 * - Prefer ConcurrentHashMap for thread-safety
 * 
 * Important:
 * - Always override equals() and hashCode() for custom key objects
 * - Implement Comparable or provide Comparator for TreeMap keys
 * - Use compute(), merge() for atomic operations
 */

