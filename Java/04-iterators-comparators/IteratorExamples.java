import java.util.*;

/**
 * Demonstrates Iterator in Java
 * 
 * Iterator: Universal mechanism for iterating over collections
 * 
 * Key methods:
 * - hasNext(): Check if more elements exist
 * - next(): Get next element
 * - remove(): Remove current element (optional operation)
 * 
 * Features:
 * - Fail-fast: Throws ConcurrentModificationException if collection modified
 * - Universal: Works with all Collection implementations
 * - Safe removal: Can remove elements during iteration
 */
public class IteratorExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Iterator Examples ===\n");
        
        demonstrateBasicIterator();
        demonstrateIteratorRemoval();
        demonstrateFailFastBehavior();
        demonstrateIteratorWithDifferentCollections();
        demonstrateForEachRemaining();
    }
    
    private static void demonstrateBasicIterator() {
        System.out.println("--- Basic Iterator Usage ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("Apple", "Banana", "Cherry", "Date"));
        
        // Get iterator
        Iterator<String> iterator = list.iterator();
        
        // Iterate using hasNext() and next()
        System.out.print("Iteration: ");
        while (iterator.hasNext()) {
            String element = iterator.next();
            System.out.print(element + " ");
        }
        System.out.println();
        
        // Iterator is exhausted after use
        System.out.println("Has next after iteration: " + iterator.hasNext());
        
        System.out.println();
    }
    
    private static void demonstrateIteratorRemoval() {
        System.out.println("--- Safe Removal with Iterator ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("Apple", "Banana", "Cherry", "Date", "Elderberry"));
        System.out.println("Original list: " + list);
        
        // Remove elements starting with 'B' or 'D'
        Iterator<String> iterator = list.iterator();
        while (iterator.hasNext()) {
            String element = iterator.next();
            if (element.startsWith("B") || element.startsWith("D")) {
                iterator.remove(); // Safe removal
            }
        }
        
        System.out.println("After removal: " + list);
        
        // Compare with unsafe removal (would throw exception)
        List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));
        System.out.println("\nOriginal numbers: " + numbers);
        
        // Safe removal with iterator
        Iterator<Integer> it = numbers.iterator();
        while (it.hasNext()) {
            Integer num = it.next();
            if (num % 2 == 0) {
                it.remove();
            }
        }
        System.out.println("After removing evens: " + numbers);
        
        System.out.println();
    }
    
    private static void demonstrateFailFastBehavior() {
        System.out.println("--- Fail-Fast Behavior ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("A", "B", "C", "D"));
        
        // This will throw ConcurrentModificationException
        try {
            Iterator<String> iterator = list.iterator();
            while (iterator.hasNext()) {
                String element = iterator.next();
                if (element.equals("B")) {
                    list.remove(element); // Modifying collection directly
                }
            }
        } catch (ConcurrentModificationException e) {
            System.out.println("Exception caught: " + e.getClass().getSimpleName());
            System.out.println("Cannot modify collection while iterating with iterator");
        }
        
        // Correct way: Use iterator.remove()
        List<String> safeList = new ArrayList<>(Arrays.asList("A", "B", "C", "D"));
        Iterator<String> safeIterator = safeList.iterator();
        while (safeIterator.hasNext()) {
            String element = safeIterator.next();
            if (element.equals("B")) {
                safeIterator.remove(); // Safe removal
            }
        }
        System.out.println("Safe removal result: " + safeList);
        
        System.out.println();
    }
    
    private static void demonstrateIteratorWithDifferentCollections() {
        System.out.println("--- Iterator with Different Collections ---");
        
        // ArrayList
        Collection<String> arrayList = new ArrayList<>(Arrays.asList("One", "Two", "Three"));
        System.out.print("ArrayList iteration: ");
        iterateCollection(arrayList);
        
        // HashSet
        Collection<String> hashSet = new HashSet<>(Arrays.asList("A", "B", "C"));
        System.out.print("HashSet iteration: ");
        iterateCollection(hashSet);
        
        // LinkedList
        Collection<String> linkedList = new LinkedList<>(Arrays.asList("X", "Y", "Z"));
        System.out.print("LinkedList iteration: ");
        iterateCollection(linkedList);
        
        System.out.println();
    }
    
    private static void demonstrateForEachRemaining() {
        System.out.println("--- forEachRemaining (Java 8+) ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("Apple", "Banana", "Cherry", "Date"));
        Iterator<String> iterator = list.iterator();
        
        // Skip first element
        if (iterator.hasNext()) {
            iterator.next();
        }
        
        // Process remaining elements
        System.out.print("Remaining elements: ");
        iterator.forEachRemaining(element -> System.out.print(element + " "));
        System.out.println();
        
        System.out.println();
    }
    
    // Helper method to demonstrate universal iterator usage
    private static void iterateCollection(Collection<String> collection) {
        Iterator<String> iterator = collection.iterator();
        while (iterator.hasNext()) {
            System.out.print(iterator.next() + " ");
        }
        System.out.println();
    }
}

/**
 * Custom collection with iterator
 */
class CustomCollection<E> implements Iterable<E> {
    private List<E> elements = new ArrayList<>();
    
    public void add(E element) {
        elements.add(element);
    }
    
    @Override
    public Iterator<E> iterator() {
        return new CustomIterator();
    }
    
    // Custom iterator implementation
    private class CustomIterator implements Iterator<E> {
        private int currentIndex = 0;
        
        @Override
        public boolean hasNext() {
            return currentIndex < elements.size();
        }
        
        @Override
        public E next() {
            if (!hasNext()) {
                throw new NoSuchElementException();
            }
            return elements.get(currentIndex++);
        }
        
        @Override
        public void remove() {
            if (currentIndex == 0) {
                throw new IllegalStateException("next() must be called before remove()");
            }
            elements.remove(--currentIndex);
        }
    }
    
    @Override
    public String toString() {
        return elements.toString();
    }
    
    public static void main(String[] args) {
        CustomCollection<String> collection = new CustomCollection<>();
        collection.add("First");
        collection.add("Second");
        collection.add("Third");
        
        System.out.println("Custom collection: " + collection);
        
        // Can use enhanced for loop (uses iterator)
        for (String item : collection) {
            System.out.println("Item: " + item);
        }
    }
}

/**
 * Key Points:
 * 
 * 1. Iterator provides universal iteration mechanism
 * 2. hasNext() checks if more elements exist
 * 3. next() returns next element and advances iterator
 * 4. remove() removes current element (must call next() first)
 * 5. Iterator is fail-fast (throws exception on concurrent modification)
 * 6. Use iterator.remove() for safe removal during iteration
 * 7. Iterator is exhausted after full iteration
 * 8. forEachRemaining() processes remaining elements (Java 8+)
 * 9. Implementing Iterable enables enhanced for loops
 * 10. Iterator works with all Collection implementations
 */

