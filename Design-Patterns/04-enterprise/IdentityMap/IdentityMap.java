/*
 * IdentityMap Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Ensure each object loads only once per session by keeping a map of IDs to instances.
 */
public class IdentityMap {
static class IdentityMap {
        static java.util.Map<String,Object> cache=new java.util.HashMap<>();
        static Object get(String key, java.util.function.Supplier<Object> loader){
            if(!cache.containsKey(key)){ cache.put(key, loader.get()); System.out.println("[IdentityMap] loaded"); }
            else System.out.println("[IdentityMap] cache hit");
            return cache.get(key);
        }
    }
    static class User { int id; User(int i){id=i;} }
    static void run(){
        java.util.function.Supplier<Object> loader=()->new User(1);
        Object a=IdentityMap.get("User:1",loader);
        Object b=IdentityMap.get("User:1",loader);
        System.out.println("Same instance: "+(a==b));
    }
    public static void main(String[] args) {
        System.out.println("=== IdentityMap Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
