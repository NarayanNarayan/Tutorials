/*
 * Outbox Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Reliably publish events by writing them to an outbox table in the same DB transaction.
 */
public class Outbox {
static class Db { static java.util.List<String> orders=new java.util.ArrayList<>(), outbox=new java.util.ArrayList<>();
        static void txSave(int id){ orders.add(""+id); outbox.add("OrderCreated:"+id); System.out.println("[DB] order+outbox tx"); } }
    static class Publisher { static void drain(){ while(!Db.outbox.isEmpty()) System.out.println("[Publisher] sent "+Db.outbox.remove(0)); } }
    static void run(){ Db.txSave(10); Publisher.drain(); }
    public static void main(String[] args) {
        System.out.println("=== Outbox Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
