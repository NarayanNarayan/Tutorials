import java.util.*;

/**
 * Demonstrates ListIterator in Java
 * 
 * ListIterator: Bidirectional iterator for List collections
 * 
 * Extends Iterator with:
 * - Bidirectional iteration (forward and backward)
 * - Index-based operations
 * - Modification during iteration (add, set)
 * 
 * Key methods:
 * - hasNext(), next() - Forward iteration
 * - hasPrevious(), previous() - Backward iteration
 * - nextIndex(), previousIndex() - Get indices
 * - add(), set() - Modify list during iteration
 * - remove() - Remove current element
 */
public class ListIteratorExamples {
    
    public static void main(String[] args) {
        System.out.println("=== ListIterator Examples ===\n");
        
        demonstrateBidirectionalIteration();
        demonstrateIndexOperations();
        demonstrateModificationDuringIteration();
        demonstrateAddAndSet();
        demonstrateComplexOperations();
    }
    
    private static void demonstrateBidirectionalIteration() {
        System.out.println("--- Bidirectional Iteration ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("Apple", "Banana", "Cherry", "Date"));
        System.out.println("List: " + list);
        
        ListIterator<String> iterator = list.listIterator();
        
        // Forward iteration
        System.out.print("Forward: ");
        while (iterator.hasNext()) {
            System.out.print(iterator.next() + " ");
        }
        System.out.println();
        
        // Backward iteration
        System.out.print("Backward: ");
        while (iterator.hasPrevious()) {
            System.out.print(iterator.previous() + " ");
        }
        System.out.println();
        
        // Can switch direction at any time
        System.out.print("Forward again: ");
        while (iterator.hasNext()) {
            System.out.print(iterator.next() + " ");
        }
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateIndexOperations() {
        System.out.println("--- Index Operations ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("A", "B", "C", "D", "E"));
        ListIterator<String> iterator = list.listIterator();
        
        System.out.println("List: " + list);
        
        // Get indices during iteration
        while (iterator.hasNext()) {
            int nextIndex = iterator.nextIndex();
            String element = iterator.next();
            System.out.println("Element: " + element + ", Next Index: " + nextIndex);
        }
        
        System.out.println();
        
        // Get previous indices
        while (iterator.hasPrevious()) {
            int prevIndex = iterator.previousIndex();
            String element = iterator.previous();
            System.out.println("Element: " + element + ", Previous Index: " + prevIndex);
        }
        
        System.out.println();
    }
    
    private static void demonstrateModificationDuringIteration() {
        System.out.println("--- Modification During Iteration ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("One", "Two", "Three", "Four"));
        System.out.println("Original: " + list);
        
        ListIterator<String> iterator = list.listIterator();
        
        // Modify elements while iterating
        while (iterator.hasNext()) {
            String element = iterator.next();
            if (element.length() == 3) {
                iterator.set(element.toUpperCase()); // Modify current element
            }
        }
        
        System.out.println("After set: " + list);
        
        System.out.println();
    }
    
    private static void demonstrateAddAndSet() {
        System.out.println("--- Add and Set Operations ---");
        
        List<Integer> list = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));
        System.out.println("Original: " + list);
        
        ListIterator<Integer> iterator = list.listIterator();
        
        // Add elements during iteration
        while (iterator.hasNext()) {
            Integer num = iterator.next();
            if (num % 2 == 0) {
                iterator.add(num * 10); // Add after current element
            }
        }
        
        System.out.println("After adding: " + list);
        
        // Reset and use set
        iterator = list.listIterator();
        while (iterator.hasNext()) {
            Integer num = iterator.next();
            if (num > 50) {
                iterator.set(num / 10); // Replace current element
            }
        }
        
        System.out.println("After set: " + list);
        
        System.out.println();
    }
    
    private static void demonstrateComplexOperations() {
        System.out.println("--- Complex Operations ---");
        
        List<String> list = new ArrayList<>(Arrays.asList("A", "B", "C"));
        System.out.println("Original: " + list);
        
        // Start from specific index
        ListIterator<String> iterator = list.listIterator(1);
        
        // Add before current position
        iterator.add("X");
        System.out.println("After add at index 1: " + list);
        
        // Move forward
        iterator.next();
        iterator.add("Y");
        System.out.println("After add at index 3: " + list);
        
        // Remove elements
        iterator = list.listIterator();
        while (iterator.hasNext()) {
            String element = iterator.next();
            if (element.equals("B") || element.equals("C")) {
                iterator.remove();
            }
        }
        System.out.println("After removal: " + list);
        
        // Replace all with uppercase
        iterator = list.listIterator();
        while (iterator.hasNext()) {
            iterator.next();
            iterator.set(iterator.previous().toUpperCase());
            iterator.next(); // Move forward again
        }
        System.out.println("After uppercase: " + list);
        
        System.out.println();
    }
}

/**
 * Example: Reversing a list using ListIterator
 */
class ListReverser {
    public static <T> void reverse(List<T> list) {
        ListIterator<T> forward = list.listIterator();
        ListIterator<T> backward = list.listIterator(list.size());
        
        for (int i = 0; i < list.size() / 2; i++) {
            T temp = forward.next();
            forward.set(backward.previous());
            backward.set(temp);
        }
    }
    
    public static void main(String[] args) {
        List<String> list = new ArrayList<>(Arrays.asList("A", "B", "C", "D", "E"));
        System.out.println("Before reverse: " + list);
        reverse(list);
        System.out.println("After reverse: " + list);
    }
}

/**
 * Example: Finding and replacing patterns
 */
class PatternReplacer {
    public static void replacePattern(List<String> list, String pattern, String replacement) {
        ListIterator<String> iterator = list.listIterator();
        while (iterator.hasNext()) {
            String element = iterator.next();
            if (element.contains(pattern)) {
                iterator.set(element.replace(pattern, replacement));
            }
        }
    }
    
    public static void main(String[] args) {
        List<String> list = new ArrayList<>(Arrays.asList("Hello", "World", "Hello Java"));
        System.out.println("Before: " + list);
        replacePattern(list, "Hello", "Hi");
        System.out.println("After: " + list);
    }
}

/**
 * Key Points:
 * 
 * 1. ListIterator extends Iterator for List collections
 * 2. Supports bidirectional iteration (forward and backward)
 * 3. Can get current index with nextIndex() and previousIndex()
 * 4. Can modify list during iteration with add() and set()
 * 5. add() inserts element after current position
 * 6. set() replaces current element (must call next() or previous() first)
 * 7. remove() removes current element
 * 8. Can start iteration from specific index: listIterator(index)
 * 9. More powerful than Iterator but only works with List
 * 10. Useful for complex list manipulations during iteration
 */

