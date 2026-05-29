/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
import java.util.*;

public class Repository {
    static class User {
        final int id; final String name;
        User(int id, String name) { this.id = id; this.name = name; }
        public String toString() { return "User(" + id + ", " + name + ")"; }
    }
    static class UserRepository {
        private final Map<Integer, User> store = new HashMap<>();
        void save(User user) { store.put(user.id, user); System.out.println("[Repository] saved " + user); }
        User find(int id) { User u = store.get(id); System.out.println("[Repository] find(" + id + ") -> " + u); return u; }
    }
    public static void main(String[] args) {
        System.out.println("=== Repository Demo ===");
        UserRepository repo = new UserRepository();
        repo.save(new User(1, "Ada"));
        repo.save(new User(2, "Lin"));
        User found = repo.find(1);
        System.out.println("Loaded: " + (found != null ? found.name : "none"));
        System.out.println("=== Done ===");
    }
}
