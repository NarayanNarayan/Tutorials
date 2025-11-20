# Java Multithreading

This folder covers all ways to create and manage threads in Java.

## Topics Covered

1. **Thread Class** - Extending Thread class
2. **Runnable Interface** - Implementing Runnable interface
3. **ExecutorService** - Thread pool management
4. **Callable and Future** - Returning values from threads
5. **CompletableFuture** - Asynchronous programming
6. **ForkJoinPool** - Divide-and-conquer parallelism
7. **Virtual Threads** - Lightweight threads (Java 21+)
8. **Structured Concurrency** - Structured task management (Java 21+)

## Files

- `ThreadClass.java` - Extending Thread class
- `RunnableInterface.java` - Implementing Runnable
- `ExecutorService.java` - Thread pools, ExecutorService
- `CallableFuture.java` - Callable interface, Future
- `CompletableFuture.java` - CompletableFuture for async operations
- `ForkJoinPool.java` - ForkJoinPool for parallel processing
- `VirtualThreads.java` - Virtual threads (Java 21+)
- `StructuredConcurrency.java` - Structured concurrency (Java 21+)

## Key Concepts

### Creating Threads
1. **Extend Thread** - Simple but limits inheritance
2. **Implement Runnable** - Flexible, recommended
3. **Use ExecutorService** - Best for production code

### Thread Management
- **ExecutorService** - Manages thread pools
- **Future** - Get results from threads
- **CompletableFuture** - Advanced async operations

### Modern Approaches
- **Virtual Threads** - Lightweight, millions of threads
- **Structured Concurrency** - Structured task lifecycle

## Best Practices

1. Prefer Runnable over extending Thread
2. Use ExecutorService for thread management
3. Use CompletableFuture for async operations
4. Consider virtual threads for I/O-bound tasks
5. Use structured concurrency for better error handling
6. Always handle InterruptedException properly
7. Use thread pools instead of creating threads directly

