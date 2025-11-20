import java.util.*;

/**
 * Demonstrates List implementations in Java
 * 
 * List: Ordered collection that allows duplicates
 * 
 * Implementations:
 * - ArrayList: Dynamic array, fast random access
 * - LinkedList: Doubly-linked list, fast insertion/deletion
 * - Vector: Thread-safe, legacy class
 * - Stack: LIFO structure, extends Vector
 */
public class ListExamples {
    
    public static void main(String[] args) {
        System.out.println("=== List Examples ===\n");
        
        demonstrateArrayList();
        demonstrateLinkedList();
        demonstrateVector();
        demonstrateStack();
        demonstrateListOperations();
    }
    
    private static void demonstrateArrayList() {
        System.out.println("--- ArrayList ---");
        
        // Create ArrayList
        List<String> arrayList = new ArrayList<>();
        
        // Add elements
        arrayList.add("Apple");
        arrayList.add("Banana");
        arrayList.add("Cherry");
        arrayList.add("Apple"); // Duplicates allowed
        
        System.out.println("ArrayList: " + arrayList);
        
        // Access by index
        System.out.println("Element at index 1: " + arrayList.get(1));
        
        // Set element
        arrayList.set(1, "Blueberry");
        System.out.println("After set: " + arrayList);
        
        // Remove element
        arrayList.remove("Cherry");
        System.out.println("After remove: " + arrayList);
        
        // Size
        System.out.println("Size: " + arrayList.size());
        
        // Contains
        System.out.println("Contains 'Apple': " + arrayList.contains("Apple"));
        
        // Index operations
        System.out.println("Index of 'Apple': " + arrayList.indexOf("Apple"));
        System.out.println("Last index of 'Apple': " + arrayList.lastIndexOf("Apple"));
        
        // Sublist
        List<String> subList = arrayList.subList(0, 2);
        System.out.println("Sublist: " + subList);
        
        System.out.println();
    }
    
    private static void demonstrateLinkedList() {
        System.out.println("--- LinkedList ---");
        
        // Create LinkedList
        LinkedList<Integer> linkedList = new LinkedList<>();
        
        // Add elements
        linkedList.add(10);
        linkedList.add(20);
        linkedList.add(30);
        linkedList.addFirst(5); // Add at beginning
        linkedList.addLast(40); // Add at end
        
        System.out.println("LinkedList: " + linkedList);
        
        // Get first and last
        System.out.println("First: " + linkedList.getFirst());
        System.out.println("Last: " + linkedList.getLast());
        
        // Remove first and last
        linkedList.removeFirst();
        linkedList.removeLast();
        System.out.println("After removing first and last: " + linkedList);
        
        // Peek (retrieve without removing)
        System.out.println("Peek first: " + linkedList.peekFirst());
        System.out.println("Peek last: " + linkedList.peekLast());
        
        // Poll (retrieve and remove)
        System.out.println("Poll first: " + linkedList.pollFirst());
        System.out.println("After poll: " + linkedList);
        
        System.out.println();
    }
    
    private static void demonstrateVector() {
        System.out.println("--- Vector (Legacy) ---");
        
        // Vector is thread-safe but slower
        Vector<String> vector = new Vector<>();
        
        vector.add("One");
        vector.add("Two");
        vector.add("Three");
        
        System.out.println("Vector: " + vector);
        
        // Vector-specific methods
        vector.addElement("Four"); // Same as add()
        System.out.println("After addElement: " + vector);
        
        System.out.println("Element at 0: " + vector.elementAt(0));
        System.out.println("First element: " + vector.firstElement());
        System.out.println("Last element: " + vector.lastElement());
        
        // Capacity (Vector-specific)
        System.out.println("Size: " + vector.size());
        System.out.println("Capacity: " + vector.capacity());
        
        System.out.println("Note: Prefer ArrayList over Vector for new code");
        System.out.println();
    }
    
    private static void demonstrateStack() {
        System.out.println("--- Stack (LIFO - Last In First Out) ---");
        
        Stack<String> stack = new Stack<>();
        
        // Push elements
        stack.push("First");
        stack.push("Second");
        stack.push("Third");
        
        System.out.println("Stack: " + stack);
        
        // Peek (view top without removing)
        System.out.println("Top element (peek): " + stack.peek());
        
        // Pop (remove and return top)
        String popped = stack.pop();
        System.out.println("Popped: " + popped);
        System.out.println("Stack after pop: " + stack);
        
        // Search (returns distance from top, -1 if not found)
        System.out.println("Search 'First': " + stack.search("First"));
        System.out.println("Search 'Second': " + stack.search("Second"));
        
        // Check if empty
        System.out.println("Is empty: " + stack.empty());
        
        System.out.println("Note: Prefer ArrayDeque over Stack for new code");
        System.out.println();
    }
    
    private static void demonstrateListOperations() {
        System.out.println("--- Common List Operations ---");
        
        List<Integer> list1 = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));
        List<Integer> list2 = new ArrayList<>(Arrays.asList(4, 5, 6, 7, 8));
        
        System.out.println("List 1: " + list1);
        System.out.println("List 2: " + list2);
        
        // Add all
        List<Integer> merged = new ArrayList<>(list1);
        merged.addAll(list2);
        System.out.println("Merged: " + merged);
        
        // Retain all (intersection)
        List<Integer> intersection = new ArrayList<>(list1);
        intersection.retainAll(list2);
        System.out.println("Intersection: " + intersection);
        
        // Remove all (difference)
        List<Integer> difference = new ArrayList<>(list1);
        difference.removeAll(list2);
        System.out.println("List1 - List2: " + difference);
        
        // Sort
        List<Integer> unsorted = new ArrayList<>(Arrays.asList(5, 2, 8, 1, 9));
        System.out.println("Unsorted: " + unsorted);
        Collections.sort(unsorted);
        System.out.println("Sorted: " + unsorted);
        
        // Reverse
        Collections.reverse(unsorted);
        System.out.println("Reversed: " + unsorted);
        
        // Shuffle
        Collections.shuffle(unsorted);
        System.out.println("Shuffled: " + unsorted);
        
        // Convert to array
        Integer[] array = unsorted.toArray(new Integer[0]);
        System.out.println("Array: " + Arrays.toString(array));
        
        // Convert array to list
        List<Integer> fromArray = Arrays.asList(array);
        System.out.println("From array: " + fromArray);
        
        System.out.println();
    }
}

/**
 * Performance Comparison:
 * 
 * ArrayList:
 * - Fast random access: O(1)
 * - Slow insertion/deletion in middle: O(n)
 * - Good for: Frequent access, less frequent modification
 * 
 * LinkedList:
 * - Slow random access: O(n)
 * - Fast insertion/deletion: O(1)
 * - Good for: Frequent insertion/deletion, less frequent access
 * 
 * Vector:
 * - Thread-safe but slower
 * - Similar performance to ArrayList
 * - Legacy class, prefer ArrayList
 * 
 * Stack:
 * - LIFO operations
 * - Legacy class, prefer ArrayDeque
 */

