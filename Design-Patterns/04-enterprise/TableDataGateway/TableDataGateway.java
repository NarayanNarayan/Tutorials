/*
 * TableDataGateway Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that acts as a Gateway to a database table, holding CRUD SQL.
 */
public class TableDataGateway {
static class UsersGateway {
        static java.util.Map<Integer,String> rows=new java.util.HashMap<>();
        static void insert(int id,String n){ rows.put(id,n); System.out.println("[Gateway] INSERT "+id); }
        static String select(int id){ String v=rows.get(id); System.out.println("[Gateway] SELECT "+id); return v; }
        static void delete(int id){ rows.remove(id); System.out.println("[Gateway] DELETE "+id); }
    }
    static void run(){ UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }
    public static void main(String[] args) {
        System.out.println("=== TableDataGateway Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
