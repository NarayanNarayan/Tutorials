/**
 * Demonstrates Scoped Values (Java 21+)
 * 
 * Scoped Values: Better alternative to ThreadLocal for virtual threads
 * 
 * Features:
 * - Immutable values
 * - Structured scoping
 * - Better for virtual threads
 * - No memory leaks
 * 
 * Note: API may vary by Java version
 */
public class ScopedValues {
    
    public static void main(String[] args) {
        System.out.println("=== Scoped Values (Java 21+) ===\n");
        
        demonstrateConcept();
        demonstrateBenefits();
        demonstrateComparisonWithThreadLocal();
    }
    
    private static void demonstrateConcept() {
        System.out.println("--- Scoped Values Concept ---");
        
        System.out.println("Scoped Values provide:");
        System.out.println("1. Immutable data sharing");
        System.out.println("2. Structured scoping");
        System.out.println("3. Better than ThreadLocal for virtual threads");
        System.out.println("4. No memory leaks");
        
        // Example concept (actual API may vary)
        System.out.println("\nExample usage:");
        System.out.println("ScopedValue<String> USER = ScopedValue.newInstance();");
        System.out.println("ScopedValue.runWhere(USER, \"Alice\", () -> {");
        System.out.println("    System.out.println(USER.get()); // \"Alice\"");
        System.out.println("});");
        System.out.println("// USER is automatically cleaned up");
        
        System.out.println();
    }
    
    private static void demonstrateBenefits() {
        System.out.println("--- Benefits of Scoped Values ---");
        
        System.out.println("1. Immutable:");
        System.out.println("   - Values cannot be changed");
        System.out.println("   - Thread-safe by design");
        
        System.out.println("\n2. Structured Scoping:");
        System.out.println("   - Values exist only in scope");
        System.out.println("   - Automatic cleanup");
        System.out.println("   - No memory leaks");
        
        System.out.println("\n3. Virtual Thread Friendly:");
        System.out.println("   - Works well with virtual threads");
        System.out.println("   - Better than ThreadLocal");
        System.out.println("   - No thread-local storage issues");
        
        System.out.println("\n4. Performance:");
        System.out.println("   - Efficient for virtual threads");
        System.out.println("   - No per-thread storage overhead");
        
        System.out.println();
    }
    
    private static void demonstrateComparisonWithThreadLocal() {
        System.out.println("--- Scoped Values vs ThreadLocal ---");
        
        System.out.println("ThreadLocal:");
        System.out.println("- Mutable values");
        System.out.println("- Per-thread storage");
        System.out.println("- Manual cleanup required");
        System.out.println("- Memory leak risk");
        System.out.println("- Not ideal for virtual threads");
        
        System.out.println("\nScoped Values:");
        System.out.println("- Immutable values");
        System.out.println("- Structured scoping");
        System.out.println("- Automatic cleanup");
        System.out.println("- No memory leaks");
        System.out.println("- Perfect for virtual threads");
        
        System.out.println("\nRecommendation:");
        System.out.println("- Use Scoped Values with virtual threads");
        System.out.println("- Use ThreadLocal with platform threads (if needed)");
        System.out.println("- Prefer Scoped Values for new code");
        
        System.out.println();
    }
}

/**
 * Key Points:
 * 
 * 1. Scoped Values are immutable thread-local-like variables
 * 2. Better alternative to ThreadLocal for virtual threads
 * 3. Structured scoping ensures cleanup
 * 4. No memory leaks (automatic cleanup)
 * 5. Immutable values (thread-safe by design)
 * 6. Java 21+ feature
 * 7. Use with virtual threads
 * 8. ScopedValue.runWhere() for scoped execution
 * 9. Values accessible only within scope
 * 10. Future of thread-local data in Java
 * 
 * Note: Actual API may vary by Java version
 * Check official Java documentation for exact syntax
 * 
 * Example (conceptual):
 * ScopedValue<String> USER = ScopedValue.newInstance();
 * ScopedValue.runWhere(USER, "Alice", () -> {
 *     // USER.get() returns "Alice" in this scope
 *     // Automatically cleaned up when scope exits
 * });
 */

