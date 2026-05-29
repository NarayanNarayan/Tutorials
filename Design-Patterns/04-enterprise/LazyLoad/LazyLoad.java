/*
 * LazyLoad Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Delay loading of associated data until it is actually accessed.
 */
public class LazyLoad {
static class OrderLinesProxy {
        int oid; java.util.List<String> lines; boolean loaded;
        OrderLinesProxy(int id){ oid=id; }
        java.util.List<String> getLines(){
            if(!loaded){ lines=java.util.Arrays.asList("item-A","item-B"); loaded=true;
                System.out.println("[LazyLoad] loaded lines for order "+oid); }
            return lines;
        }
    }
    static void run(){
        OrderLinesProxy p=new OrderLinesProxy(42);
        System.out.println("[LazyLoad] proxy created");
        System.out.println("Count: "+p.getLines().size());
    }
    public static void main(String[] args) {
        System.out.println("=== LazyLoad Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
