/*
 * ActiveRecord Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that wraps a database row and carries both data and access methods.
 */
public class ActiveRecord {
static class User {
        static java.util.Map<Integer,String> table = new java.util.HashMap<>();
        static { table.put(1,"Ada"); }
        int id; String name;
        User(int i,String n){id=i;name=n;}
        void save(){ table.put(id,name); System.out.println("[ActiveRecord] save id="+id); }
        static User find(int id){ String n=table.get(id); System.out.println("[ActiveRecord] find("+id+")"); return n==null?null:new User(id,n); }
    }
    static void run(){ User u=new User(2,"Lin"); u.save(); User f=User.find(2); }
    public static void main(String[] args) {
        System.out.println("=== ActiveRecord Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
