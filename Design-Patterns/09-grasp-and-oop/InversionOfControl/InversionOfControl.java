/*
 * InversionOfControl Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Framework controls flow and calls application code via hooks/callbacks.
 */
public class InversionOfControl {
interface Plugin { void onStart(); }
    static class AuditPlugin implements Plugin { public void onStart(){ System.out.println("[Plugin] audit hook"); } }
    static class Framework {
        java.util.List<Plugin> plugins=new java.util.ArrayList<>();
        void register(Plugin p){ plugins.add(p); }
        void run(){ System.out.println("[IoC] framework starting"); for(Plugin p: plugins) p.onStart(); }
    }
    static void run(){ Framework fw=new Framework(); fw.register(new AuditPlugin()); fw.run(); }
    public static void main(String[] args) {
        System.out.println("=== InversionOfControl Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
