/*
 * NullObject Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Use a no-op object instead of null checks.
 */
public class NullObject {
interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class NullLogger implements Logger { public void info(String m){} }
    static void greet(Logger l,String n){ l.info("hello "+n); System.out.println("[App] greeted "+n); }
    static void run(){ greet(new NullLogger(),"Ada"); greet(new ConsoleLogger(),"Lin"); }
    public static void main(String[] args) {
        System.out.println("=== NullObject Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
