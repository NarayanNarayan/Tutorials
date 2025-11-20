import java.util.concurrent.*;
import java.util.stream.IntStream;

/**
 * Demonstrates ForkJoinPool
 * 
 * ForkJoinPool: Specialized ExecutorService for divide-and-conquer tasks
 * 
 * Features:
 * - Work-stealing algorithm
 * - Recursive task splitting
 * - Efficient for parallel processing
 */
public class ForkJoinPool {
    
    public static void main(String[] args) {
        System.out.println("=== ForkJoinPool Examples ===\n");
        
        demonstrateRecursiveTask();
        demonstrateRecursiveAction();
        demonstrateParallelStream();
    }
    
    private static void demonstrateRecursiveTask() {
        System.out.println("--- RecursiveTask (Returns Value) ---");
        
        java.util.concurrent.ForkJoinPool pool = new java.util.concurrent.ForkJoinPool();
        
        SumTask task = new SumTask(1, 100);
        Long result = pool.invoke(task);
        
        System.out.println("Sum from 1 to 100: " + result);
        
        pool.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateRecursiveAction() {
        System.out.println("--- RecursiveAction (No Return Value) ---");
        
        java.util.concurrent.ForkJoinPool pool = new java.util.concurrent.ForkJoinPool();
        
        PrintAction action = new PrintAction(1, 10);
        pool.invoke(action);
        
        pool.shutdown();
        
        System.out.println();
    }
    
    private static void demonstrateParallelStream() {
        System.out.println("--- Parallel Stream Uses ForkJoinPool ---");
        
        long sum = IntStream.range(1, 1000000)
            .parallel()
            .sum();
        
        System.out.println("Parallel sum: " + sum);
        
        System.out.println();
    }
}

/**
 * RecursiveTask example: Sum numbers
 */
class SumTask extends RecursiveTask<Long> {
    private static final int THRESHOLD = 10;
    private int start;
    private int end;
    
    public SumTask(int start, int end) {
        this.start = start;
        this.end = end;
    }
    
    @Override
    protected Long compute() {
        if (end - start <= THRESHOLD) {
            // Base case: compute directly
            long sum = 0;
            for (int i = start; i <= end; i++) {
                sum += i;
            }
            return sum;
        } else {
            // Split task
            int mid = (start + end) / 2;
            SumTask left = new SumTask(start, mid);
            SumTask right = new SumTask(mid + 1, end);
            
            left.fork();
            Long rightResult = right.compute();
            Long leftResult = left.join();
            
            return leftResult + rightResult;
        }
    }
}

/**
 * RecursiveAction example: Print numbers
 */
class PrintAction extends RecursiveAction {
    private static final int THRESHOLD = 3;
    private int start;
    private int end;
    
    public PrintAction(int start, int end) {
        this.start = start;
        this.end = end;
    }
    
    @Override
    protected void compute() {
        if (end - start <= THRESHOLD) {
            // Base case: print directly
            for (int i = start; i <= end; i++) {
                System.out.print(i + " ");
            }
        } else {
            // Split task
            int mid = (start + end) / 2;
            PrintAction left = new PrintAction(start, mid);
            PrintAction right = new PrintAction(mid + 1, end);
            
            invokeAll(left, right);
        }
    }
}

/**
 * Key Points:
 * 
 * 1. ForkJoinPool for divide-and-conquer tasks
 * 2. Work-stealing algorithm for efficiency
 * 3. RecursiveTask returns value
 * 4. RecursiveAction doesn't return value
 * 5. fork() - submit subtask
 * 6. join() - wait for result
 * 7. invokeAll() - invoke multiple tasks
 * 8. Used by parallel streams
 * 9. Efficient for parallel processing
 * 10. Best for recursive, parallelizable tasks
 */

