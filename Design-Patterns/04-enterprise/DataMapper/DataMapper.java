/*
 * DataMapper Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Move data between domain objects and database while keeping them independent.
 */
public class DataMapper {
static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UserMapper {
        static java.util.Map<Integer,String[]> db = new java.util.HashMap<>();
        static { db.put(1, new String[]{"Ada","Lovelace"}); }
        static User toDomain(int id){ String[] r=db.get(id); if(r==null) return null;
            User u=new User(id,r[0]+" "+r[1]); System.out.println("[Mapper] to_domain("+id+")"); return u; }
        static void insert(User u){ db.put(u.id, u.name.split(" ",2)); System.out.println("[Mapper] insert("+u.id+")"); }
    }
    static void run(){ User u=UserMapper.toDomain(1); if(u!=null) UserMapper.insert(u); }
    public static void main(String[] args) {
        System.out.println("=== DataMapper Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
