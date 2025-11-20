# Java Synchronization

This folder covers all synchronization mechanisms in Java for thread safety.

## Topics Covered

1. **Synchronized Methods** - Synchronized keyword on methods
2. **Synchronized Blocks** - Synchronized blocks with locks
3. **Locks** - ReentrantLock, ReadWriteLock
4. **Semaphores** - Controlling access to resources
5. **CountDownLatch** - Waiting for multiple threads
6. **CyclicBarrier** - Synchronizing at barrier points
7. **Atomic Operations** - Atomic classes for thread-safe operations
8. **ThreadLocal** - Thread-local variables
9. **Scoped Values** - Scoped values for virtual threads (Java 21+)

## Files

- `SynchronizedMethods.java` - Synchronized methods
- `SynchronizedBlocks.java` - Synchronized blocks
- `Locks.java` - ReentrantLock, ReadWriteLock
- `Semaphores.java` - Semaphore for resource control
- `CountDownLatch.java` - CountDownLatch synchronization
- `CyclicBarrier.java` - CyclicBarrier synchronization
- `AtomicOperations.java` - Atomic classes (covered in keywords, but here for completeness)
- `ThreadLocal.java` - Thread-local variables
- `ScopedValues.java` - Scoped values (Java 21+)

## Key Concepts

### Synchronization Mechanisms
- **synchronized** - Built-in synchronization
- **Locks** - More flexible than synchronized
- **Atomic classes** - Lock-free thread-safe operations
- **Concurrency utilities** - Higher-level synchronization

### Thread Safety
- **Mutual exclusion** - Only one thread at a time
- **Visibility** - Changes visible to all threads
- **Atomicity** - Operations complete atomically

## Best Practices

1. Use synchronized for simple cases
2. Use Locks for more flexibility
3. Prefer atomic classes for single variables
4. Use ThreadLocal for thread-specific data
5. Use Scoped Values with virtual threads
6. Minimize lock scope
7. Avoid deadlocks
8. Consider lock-free alternatives

