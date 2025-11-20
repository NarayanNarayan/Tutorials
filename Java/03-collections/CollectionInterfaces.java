import java.util.*;

/**
 * Demonstrates Collection Interfaces in Java
 * 
 * Main interfaces:
 * - Collection: Root interface for all collections
 * - List: Ordered collection with duplicates
 * - Set: Collection without duplicates
 * - Map: Key-value pairs (not a Collection)
 * - Queue: FIFO structure
 * - Iterable: Enables for-each loops
 */
public class CollectionInterfaces {
    
    public static void main(String[] args) {
        System.out.println("=== Collection Interfaces Examples ===\n");
        
        demonstrateCollectionInterface();
        demonstrateListInterface();
        demonstrateSetInterface();
        demonstrateMapInterface();
        demonstrateQueueInterface();
        demonstrateIterableInterface();
    }
    
    private static void demonstrateCollectionInterface() {
        System.out.println("--- Collection Interface (Root Interface) ---");
        
        Collection<String> collection = new ArrayList<>();
        
        // Basic operations
        collection.add("One");
        collection.add("Two");
        collection.add("Three");
        System.out.println("Collection: " + collection);
        System.out.println("Size: " + collection.size());
        System.out.println("Is empty: " + collection.isEmpty());
        System.out.println("Contains 'Two': " + collection.contains("Two"));
        
        // Bulk operations
        Collection<String> other = Arrays.asList("Three", "Four", "Five");
        collection.addAll(other);
        System.out.println("After addAll: " + collection);
        
        collection.removeAll(Arrays.asList("One", "Two"));
        System.out.println("After removeAll: " + collection);
        
        collection.retainAll(Arrays.asList("Three", "Four"));
        System.out.println("After retainAll: " + collection);
        
        // Convert to array
        String[] array = collection.toArray(new String[0]);
        System.out.println("Array: " + Arrays.toString(array));
        
        // Clear
        collection.clear();
        System.out.println("After clear: " + collection);
        
        System.out.println();
    }
    
    private static void demonstrateListInterface() {
        System.out.println("--- List Interface ---");
        
        List<Integer> list = new ArrayList<>();
        list.add(1);
        list.add(2);
        list.add(3);
        list.add(4);
        list.add(5);
        
        System.out.println("List: " + list);
        
        // Index-based operations
        System.out.println("Element at index 2: " + list.get(2));
        list.set(2, 30);
        System.out.println("After set: " + list);
        
        list.add(2, 25); // Insert at index
        System.out.println("After insert: " + list);
        
        list.remove(2); // Remove at index
        System.out.println("After remove: " + list);
        
        // Search operations
        System.out.println("Index of 4: " + list.indexOf(4));
        System.out.println("Last index of 4: " + list.lastIndexOf(4));
        
        // Sublist
        List<Integer> subList = list.subList(1, 4);
        System.out.println("Sublist: " + subList);
        
        // ListIterator
        ListIterator<Integer> it = list.listIterator();
        System.out.print("Forward iteration: ");
        while (it.hasNext()) {
            System.out.print(it.next() + " ");
        }
        System.out.println();
        
        System.out.print("Backward iteration: ");
        while (it.hasPrevious()) {
            System.out.print(it.previous() + " ");
        }
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateSetInterface() {
        System.out.println("--- Set Interface ---");
        
        Set<String> set = new HashSet<>();
        set.add("Apple");
        set.add("Banana");
        set.add("Cherry");
        set.add("Apple"); // Duplicate ignored
        
        System.out.println("Set: " + set);
        System.out.println("Size: " + set.size()); // 3, not 4
        
        // Set operations
        Set<String> set1 = new HashSet<>(Arrays.asList("A", "B", "C"));
        Set<String> set2 = new HashSet<>(Arrays.asList("C", "D", "E"));
        
        // Union
        Set<String> union = new HashSet<>(set1);
        union.addAll(set2);
        System.out.println("Union: " + union);
        
        // Intersection
        Set<String> intersection = new HashSet<>(set1);
        intersection.retainAll(set2);
        System.out.println("Intersection: " + intersection);
        
        // Difference
        Set<String> difference = new HashSet<>(set1);
        difference.removeAll(set2);
        System.out.println("Difference: " + difference);
        
        System.out.println();
    }
    
    private static void demonstrateMapInterface() {
        System.out.println("--- Map Interface (Not a Collection) ---");
        
        Map<String, Integer> map = new HashMap<>();
        map.put("One", 1);
        map.put("Two", 2);
        map.put("Three", 3);
        
        System.out.println("Map: " + map);
        
        // Key operations
        Set<String> keys = map.keySet();
        System.out.println("Keys: " + keys);
        
        // Value operations
        Collection<Integer> values = map.values();
        System.out.println("Values: " + values);
        
        // Entry operations
        Set<Map.Entry<String, Integer>> entries = map.entrySet();
        System.out.println("Entries: " + entries);
        
        // Entry iteration
        for (Map.Entry<String, Integer> entry : entries) {
            System.out.println(entry.getKey() + " = " + entry.getValue());
        }
        
        // Map operations
        map.putIfAbsent("Four", 4);
        map.replace("Two", 20);
        map.remove("Three");
        
        System.out.println("After operations: " + map);
        
        System.out.println();
    }
    
    private static void demonstrateQueueInterface() {
        System.out.println("--- Queue Interface ---");
        
        Queue<String> queue = new LinkedList<>();
        queue.offer("First");
        queue.offer("Second");
        queue.offer("Third");
        
        System.out.println("Queue: " + queue);
        
        // Queue operations
        System.out.println("Peek: " + queue.peek());
        System.out.println("Poll: " + queue.poll());
        System.out.println("After poll: " + queue);
        
        // PriorityQueue
        Queue<Integer> priorityQueue = new PriorityQueue<>();
        priorityQueue.offer(5);
        priorityQueue.offer(2);
        priorityQueue.offer(8);
        priorityQueue.offer(1);
        
        System.out.print("PriorityQueue polling: ");
        while (!priorityQueue.isEmpty()) {
            System.out.print(priorityQueue.poll() + " ");
        }
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateIterableInterface() {
        System.out.println("--- Iterable Interface (Enables for-each) ---");
        
        Collection<String> collection = Arrays.asList("A", "B", "C", "D");
        
        // Enhanced for loop (uses Iterable)
        System.out.print("Enhanced for loop: ");
        for (String item : collection) {
            System.out.print(item + " ");
        }
        System.out.println();
        
        // Iterator
        System.out.print("Iterator: ");
        Iterator<String> it = collection.iterator();
        while (it.hasNext()) {
            System.out.print(it.next() + " ");
        }
        System.out.println();
        
        // forEach (Java 8+)
        System.out.print("forEach: ");
        collection.forEach(item -> System.out.print(item + " "));
        System.out.println();
        
        // Remove during iteration
        List<String> modifiable = new ArrayList<>(Arrays.asList("A", "B", "C", "D"));
        Iterator<String> iterator = modifiable.iterator();
        while (iterator.hasNext()) {
            String item = iterator.next();
            if (item.equals("B")) {
                iterator.remove(); // Safe removal
            }
        }
        System.out.println("After removal: " + modifiable);
        
        System.out.println();
    }
}

/**
 * Custom collection implementing Collection interface
 */
class CustomCollection<E> implements Collection<E> {
    private List<E> elements = new ArrayList<>();
    
    @Override
    public int size() {
        return elements.size();
    }
    
    @Override
    public boolean isEmpty() {
        return elements.isEmpty();
    }
    
    @Override
    public boolean contains(Object o) {
        return elements.contains(o);
    }
    
    @Override
    public Iterator<E> iterator() {
        return elements.iterator();
    }
    
    @Override
    public Object[] toArray() {
        return elements.toArray();
    }
    
    @Override
    public <T> T[] toArray(T[] a) {
        return elements.toArray(a);
    }
    
    @Override
    public boolean add(E e) {
        return elements.add(e);
    }
    
    @Override
    public boolean remove(Object o) {
        return elements.remove(o);
    }
    
    @Override
    public boolean containsAll(Collection<?> c) {
        return elements.containsAll(c);
    }
    
    @Override
    public boolean addAll(Collection<? extends E> c) {
        return elements.addAll(c);
    }
    
    @Override
    public boolean removeAll(Collection<?> c) {
        return elements.removeAll(c);
    }
    
    @Override
    public boolean retainAll(Collection<?> c) {
        return elements.retainAll(c);
    }
    
    @Override
    public void clear() {
        elements.clear();
    }
    
    @Override
    public String toString() {
        return elements.toString();
    }
}

/**
 * Key Points:
 * 
 * Collection Interface:
 * - Root interface for List, Set, Queue
 * - Defines basic operations: add, remove, contains, size, etc.
 * - Bulk operations: addAll, removeAll, retainAll
 * 
 * List Interface:
 * - Extends Collection
 * - Ordered collection with duplicates
 * - Index-based access
 * - ListIterator for bidirectional iteration
 * 
 * Set Interface:
 * - Extends Collection
 * - No duplicates
 * - No index-based access
 * 
 * Map Interface:
 * - NOT a Collection
 * - Key-value pairs
 * - Separate keySet(), values(), entrySet() views
 * 
 * Queue Interface:
 * - Extends Collection
 * - FIFO operations
 * - PriorityQueue for priority-based ordering
 * 
 * Iterable Interface:
 * - Enables enhanced for loops
 * - Provides iterator() method
 * - forEach() method (Java 8+)
 */

