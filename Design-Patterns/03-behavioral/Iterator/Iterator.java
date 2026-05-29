/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog implements Iterable<String> {
    private final java.util.List<String> ids = new java.util.ArrayList<>();
    void add(String id){ ids.add(id); }
    public java.util.Iterator<String> iterator(){ return ids.iterator(); }
}
public class Iterator { public static void main(String[] args){ System.out.println("=== Iterator Demo ==="); OrderBacklog backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (String id: backlog) System.out.println("Dispatch " + id); System.out.println("=== Done ==="); } }
