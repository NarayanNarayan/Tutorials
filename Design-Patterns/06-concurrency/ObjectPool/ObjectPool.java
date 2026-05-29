/*
 * ObjectPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse expensive objects instead of creating and destroying them repeatedly.
 */
public class ObjectPool {
static class Connection { static int seq; int id; Connection(){ id=++seq; System.out.println("[Pool] created "+id); } }
    static class ObjectPool {
        java.util.Stack<Connection> free=new java.util.Stack<>();
        ObjectPool(int n){ for(int i=0;i<n;i++) free.push(new Connection()); }
        Connection acquire(){ Connection c=free.pop(); System.out.println("[Pool] acquire "+c.id); return c; }
        void release(Connection c){ free.push(c); System.out.println("[Pool] release "+c.id); }
    }
    static void run(){ ObjectPool p=new ObjectPool(2); Connection c=p.acquire(); p.release(c); p.acquire(); }
    public static void main(String[] args) {
        System.out.println("=== ObjectPool Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
