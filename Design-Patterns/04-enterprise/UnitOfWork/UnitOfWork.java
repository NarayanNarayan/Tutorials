/*
 * UnitOfWork Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Track changes to objects during a business transaction and commit atomically.
 */
public class UnitOfWork {
static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UnitOfWork {
        java.util.List<User> nw=new java.util.ArrayList<>(), dr=new java.util.ArrayList<>();
        void registerNew(User u){ nw.add(u); System.out.println("[UoW] new "+u.id); }
        void registerDirty(User u){ dr.add(u); System.out.println("[UoW] dirty "+u.id); }
        void commit(){ System.out.println("[UoW] commit "+nw.size()+" new, "+dr.size()+" dirty"); nw.clear(); dr.clear(); }
    }
    static void run(){ UnitOfWork u=new UnitOfWork(); User ada=new User(1,"Ada"); u.registerNew(ada); ada.name="Augusta"; u.registerDirty(ada); u.commit(); }
    public static void main(String[] args) {
        System.out.println("=== UnitOfWork Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
