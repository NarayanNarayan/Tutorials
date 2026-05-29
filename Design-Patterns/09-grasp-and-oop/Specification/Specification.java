/*
 * Specification Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Encapsulate business rules as composable predicate objects.
 */
public class Specification {
interface Spec { boolean isSatisfiedBy(java.util.Map<String,Object> c); }
    static class AgeOver implements Spec { int n; AgeOver(int n){this.n=n;}
        public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (int)c.get("age")>=n; } }
    static class ActiveSpec implements Spec { public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (boolean)c.get("active"); } }
    static void run(){
        java.util.Map<String,Object> ada=new java.util.HashMap<>();
        ada.put("age",30); ada.put("active",true);
        boolean ok=new AgeOver(18).isSatisfiedBy(ada) && new ActiveSpec().isSatisfiedBy(ada);
        System.out.println("[Spec] Ada eligible="+ok);
    }
    public static void main(String[] args) {
        System.out.println("=== Specification Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
