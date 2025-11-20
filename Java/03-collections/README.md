# Java Collections Framework

This folder covers the Java Collections Framework, which provides data structures for storing and manipulating groups of objects.

## Topics Covered

1. **Lists** - Ordered collections that allow duplicates
2. **Sets** - Collections that don't allow duplicates
3. **Maps** - Key-value pair collections
4. **Queues** - FIFO (First-In-First-Out) data structures
5. **Collection Interfaces** - Common interfaces and operations

## Files

- `ListExamples.java` - ArrayList, LinkedList, Vector, Stack
- `SetExamples.java` - HashSet, LinkedHashSet, TreeSet
- `MapExamples.java` - HashMap, LinkedHashMap, TreeMap, Hashtable
- `QueueExamples.java` - Queue, PriorityQueue, Deque, ArrayDeque
- `CollectionInterfaces.java` - Collection, List, Set, Map interfaces

## Collection Hierarchy

```
Collection (Interface)
├── List (Interface)
│   ├── ArrayList
│   ├── LinkedList
│   ├── Vector
│   └── Stack
├── Set (Interface)
│   ├── HashSet
│   ├── LinkedHashSet
│   └── TreeSet
└── Queue (Interface)
    ├── PriorityQueue
    └── Deque (Interface)
        └── ArrayDeque

Map (Interface)
├── HashMap
├── LinkedHashMap
├── TreeMap
└── Hashtable
```

## Key Concepts

### List
- **ArrayList**: Dynamic array, fast random access
- **LinkedList**: Doubly-linked list, fast insertion/deletion
- **Vector**: Thread-safe but slower, legacy class
- **Stack**: LIFO (Last-In-First-Out) structure

### Set
- **HashSet**: Unordered, fastest, uses hashing
- **LinkedHashSet**: Maintains insertion order
- **TreeSet**: Sorted order, uses Red-Black tree

### Map
- **HashMap**: Unordered, fastest, allows one null key
- **LinkedHashMap**: Maintains insertion order
- **TreeMap**: Sorted by keys
- **Hashtable**: Thread-safe, legacy, no null keys/values

### Queue
- **PriorityQueue**: Elements ordered by priority
- **ArrayDeque**: Double-ended queue, can be used as stack or queue

## Best Practices

1. Use ArrayList for most list operations
2. Use HashSet for fast lookups when order doesn't matter
3. Use LinkedHashSet when you need insertion order
4. Use TreeSet/TreeMap when you need sorted order
5. Use HashMap for most map operations
6. Prefer ArrayList over Vector (Vector is legacy)
7. Use ArrayDeque instead of Stack (Stack is legacy)
8. Consider thread-safety: use ConcurrentHashMap for concurrent access

## Common Operations

- **add()** - Add element
- **remove()** - Remove element
- **contains()** - Check if element exists
- **size()** - Get number of elements
- **isEmpty()** - Check if empty
- **clear()** - Remove all elements
- **iterator()** - Get iterator for iteration

