import java.util.concurrent.*;

/**
 * Demonstrates Structured Concurrency (Java 21+)
 * 
 * Structured Concurrency: Structured approach to concurrent programming
 * 
 * Features:
 * - Tasks complete before method returns
 * - Proper error handling
 * - Cancellation propagation
 * - Better code organization
 */
public class StructuredConcurrency {
    
    public static void main(String[] args) {
        System.out.println("=== Structured Concurrency (Java 21+) ===\n");
        
        demonstrateConcept();
        demonstrateBenefits();
        demonstrateErrorHandling();
    }
    
    private static void demonstrateConcept() {
        System.out.println("--- Structured Concurrency Concept ---");
        
        System.out.println("Structured concurrency ensures:");
        System.out.println("1. All subtasks complete before method returns");
        System.out.println("2. If method returns, all tasks are done");
        System.out.println("3. If method throws exception, all tasks are cancelled");
        System.out.println("4. Proper resource cleanup");
        
        // Example concept (actual API may vary by Java version)
        System.out.println("\nExample structure:");
        System.out.println("try (StructuredTaskScope scope = new StructuredTaskScope()) {");
        System.out.println("    Future<String> task1 = scope.fork(() -> \"Result 1\");");
        System.out.println("    Future<String> task2 = scope.fork(() -> \"Result 2\");");
        System.out.println("    scope.join(); // Wait for all tasks");
        System.out.println("    return task1.resultNow() + task2.resultNow();");
        System.out.println("} // All tasks guaranteed to be done here");
        
        System.out.println();
    }
    
    private static void demonstrateBenefits() {
        System.out.println("--- Benefits of Structured Concurrency ---");
        
        System.out.println("1. Guaranteed cleanup:");
        System.out.println("   - All tasks complete before scope closes");
        System.out.println("   - No orphaned threads");
        
        System.out.println("\n2. Error handling:");
        System.out.println("   - If any task fails, others are cancelled");
        System.out.println("   - Exception propagation is clear");
        
        System.out.println("\n3. Cancellation:");
        System.out.println("   - Cancelling scope cancels all tasks");
        System.out.println("   - Proper cleanup on cancellation");
        
        System.out.println("\n4. Readability:");
        System.out.println("   - Clear task boundaries");
        System.out.println("   - Easier to reason about");
        
        System.out.println();
    }
    
    private static void demonstrateErrorHandling() {
        System.out.println("--- Error Handling in Structured Concurrency ---");
        
        System.out.println("Example error handling:");
        System.out.println("try (StructuredTaskScope scope = new StructuredTaskScope()) {");
        System.out.println("    Future<String> task1 = scope.fork(() -> doWork1());");
        System.out.println("    Future<String> task2 = scope.fork(() -> doWork2());");
        System.out.println("    scope.join();");
        System.out.println("    return task1.resultNow() + task2.resultNow();");
        System.out.println("} catch (ExecutionException e) {");
        System.out.println("    // Handle error - all tasks already cancelled");
        System.out.println("}");
        
        System.out.println("\nBenefits:");
        System.out.println("- If task1 fails, task2 is automatically cancelled");
        System.out.println("- No need to manually cancel remaining tasks");
        System.out.println("- Clean error handling");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Structured concurrency provides structured approach to concurrency
 * 2. Tasks are organized in scopes
 * 3. All tasks in scope complete before scope closes
 * 4. If scope closes (normally or with exception), all tasks are handled
 * 5. No orphaned threads
 * 6. Better error handling
 * 7. Automatic cancellation propagation
 * 8. Java 21+ feature (preview in earlier versions)
 * 9. Works well with virtual threads
 * 10. Future of concurrent programming in Java
 * 
 * Note: Actual API may vary by Java version
 * Check official Java documentation for exact syntax
 */

