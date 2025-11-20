import java.util.*;

/**
 * Demonstrates Queue implementations in Java
 * 
 * Queue: FIFO (First-In-First-Out) data structure
 * 
 * Implementations:
 * - Queue: Basic queue interface
 * - PriorityQueue: Elements ordered by priority
 * - Deque: Double-ended queue
 * - ArrayDeque: Array-based deque, can be used as stack or queue
 */
public class QueueExamples {
    
    public static void main(String[] args) {
        System.out.println("=== Queue Examples ===\n");
        
        demonstrateBasicQueue();
        demonstratePriorityQueue();
        demonstrateDeque();
        demonstrateArrayDeque();
        demonstrateQueueAsStack();
    }
    
    private static void demonstrateBasicQueue() {
        System.out.println("--- Basic Queue (FIFO) ---");
        
        Queue<String> queue = new LinkedList<>();
        
        // Add elements (offer is preferred over add)
        queue.offer("First");
        queue.offer("Second");
        queue.offer("Third");
        
        System.out.println("Queue: " + queue);
        
        // Peek (view head without removing)
        System.out.println("Head (peek): " + queue.peek());
        System.out.println("Queue after peek: " + queue);
        
        // Poll (remove and return head)
        String head = queue.poll();
        System.out.println("Polled: " + head);
        System.out.println("Queue after poll: " + queue);
        
        // Element (throws exception if empty)
        System.out.println("Element: " + queue.element());
        
        // Remove (throws exception if empty)
        String removed = queue.remove();
        System.out.println("Removed: " + removed);
        System.out.println("Queue: " + queue);
        
        System.out.println();
    }
    
    private static void demonstratePriorityQueue() {
        System.out.println("--- PriorityQueue (Ordered by Priority) ---");
        
        // Natural ordering (ascending)
        PriorityQueue<Integer> pq = new PriorityQueue<>();
        pq.offer(5);
        pq.offer(2);
        pq.offer(8);
        pq.offer(1);
        pq.offer(9);
        
        System.out.println("PriorityQueue: " + pq);
        System.out.print("Polling (ascending order): ");
        while (!pq.isEmpty()) {
            System.out.print(pq.poll() + " ");
        }
        System.out.println();
        
        // Custom ordering (descending)
        PriorityQueue<Integer> descending = new PriorityQueue<>(Collections.reverseOrder());
        descending.offer(5);
        descending.offer(2);
        descending.offer(8);
        descending.offer(1);
        descending.offer(9);
        
        System.out.print("Polling (descending order): ");
        while (!descending.isEmpty()) {
            System.out.print(descending.poll() + " ");
        }
        System.out.println();
        
        // Custom comparator
        PriorityQueue<Person> personQueue = new PriorityQueue<>(
            Comparator.comparing(Person::getAge)
        );
        personQueue.offer(new Person("Alice", 30));
        personQueue.offer(new Person("Bob", 25));
        personQueue.offer(new Person("Charlie", 35));
        
        System.out.print("People by age: ");
        while (!personQueue.isEmpty()) {
            System.out.print(personQueue.poll() + " ");
        }
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateDeque() {
        System.out.println("--- Deque (Double-Ended Queue) ---");
        
        Deque<String> deque = new ArrayDeque<>();
        
        // Add at both ends
        deque.addFirst("Front1");
        deque.addLast("Back1");
        deque.addFirst("Front2");
        deque.addLast("Back2");
        
        System.out.println("Deque: " + deque);
        
        // Peek at both ends
        System.out.println("First: " + deque.peekFirst());
        System.out.println("Last: " + deque.peekLast());
        
        // Remove from both ends
        System.out.println("Remove first: " + deque.removeFirst());
        System.out.println("Remove last: " + deque.removeLast());
        System.out.println("Deque: " + deque);
        
        // Offer methods (return false if capacity exceeded)
        deque.offerFirst("NewFront");
        deque.offerLast("NewBack");
        System.out.println("After offer: " + deque);
        
        // Poll methods (return null if empty)
        System.out.println("Poll first: " + deque.pollFirst());
        System.out.println("Poll last: " + deque.pollLast());
        
        System.out.println();
    }
    
    private static void demonstrateArrayDeque() {
        System.out.println("--- ArrayDeque (Array-based Deque) ---");
        
        ArrayDeque<Integer> arrayDeque = new ArrayDeque<>();
        
        // Add elements
        arrayDeque.add(10);
        arrayDeque.add(20);
        arrayDeque.add(30);
        
        System.out.println("ArrayDeque: " + arrayDeque);
        
        // Add first and last
        arrayDeque.addFirst(5);
        arrayDeque.addLast(35);
        System.out.println("After addFirst/addLast: " + arrayDeque);
        
        // Remove first and last
        System.out.println("Remove first: " + arrayDeque.removeFirst());
        System.out.println("Remove last: " + arrayDeque.removeLast());
        System.out.println("After remove: " + arrayDeque);
        
        // Iterate
        System.out.print("Iteration: ");
        for (Integer num : arrayDeque) {
            System.out.print(num + " ");
        }
        System.out.println();
        
        // Descending iterator
        System.out.print("Descending iteration: ");
        Iterator<Integer> descIt = arrayDeque.descendingIterator();
        while (descIt.hasNext()) {
            System.out.print(descIt.next() + " ");
        }
        System.out.println();
        
        System.out.println();
    }
    
    private static void demonstrateQueueAsStack() {
        System.out.println("--- Using ArrayDeque as Stack (LIFO) ---");
        
        // ArrayDeque can be used as a stack (better than Stack class)
        Deque<String> stack = new ArrayDeque<>();
        
        // Push (add to top)
        stack.push("First");
        stack.push("Second");
        stack.push("Third");
        
        System.out.println("Stack: " + stack);
        
        // Peek (view top)
        System.out.println("Top (peek): " + stack.peek());
        
        // Pop (remove from top)
        System.out.println("Pop: " + stack.pop());
        System.out.println("Pop: " + stack.pop());
        System.out.println("Stack after pops: " + stack);
        
        System.out.println("Note: Prefer ArrayDeque over Stack class");
        System.out.println();
    }
}

/**
 * Person class for PriorityQueue example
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
    public String toString() {
        return name + "(" + age + ")";
    }
}

/**
 * Example: Task scheduler using PriorityQueue
 */
class TaskScheduler {
    private PriorityQueue<Task> taskQueue;
    
    public TaskScheduler() {
        taskQueue = new PriorityQueue<>(Comparator.comparing(Task::getPriority));
    }
    
    public void addTask(Task task) {
        taskQueue.offer(task);
    }
    
    public Task getNextTask() {
        return taskQueue.poll();
    }
    
    public boolean hasTasks() {
        return !taskQueue.isEmpty();
    }
}

class Task {
    private String name;
    private int priority; // Lower number = higher priority
    
    public Task(String name, int priority) {
        this.name = name;
        this.priority = priority;
    }
    
    public String getName() {
        return name;
    }
    
    public int getPriority() {
        return priority;
    }
    
    @Override
    public String toString() {
        return name + " (Priority: " + priority + ")";
    }
}

/**
 * Key Points:
 * 
 * Queue:
 * - FIFO (First-In-First-Out)
 * - offer()/poll() - return null/false on failure
 * - add()/remove() - throw exception on failure
 * - peek()/element() - view head without removing
 * 
 * PriorityQueue:
 * - Elements ordered by priority
 * - Natural ordering or custom Comparator
 * - Head is always the smallest element
 * - O(log n) for insertion, O(1) for peek
 * 
 * Deque:
 * - Double-ended queue
 * - Can add/remove from both ends
 * - Can be used as stack or queue
 * 
 * ArrayDeque:
 * - Array-based implementation
 * - Faster than LinkedList for most operations
 * - No capacity restrictions
 * - Better than Stack class for stack operations
 * 
 * Best Practices:
 * - Use ArrayDeque instead of Stack
 * - Use PriorityQueue for priority-based processing
 * - Prefer offer/poll over add/remove (no exceptions)
 */

