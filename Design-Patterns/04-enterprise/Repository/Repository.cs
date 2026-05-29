/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
class User { public int Id { get; } public string Name { get; } public User(int id, string name){ Id=id; Name=name; } }
class UserRepository {
    private readonly Dictionary<int, User> store = new();
    public void Save(User u){ store[u.Id]=u; Console.WriteLine($"[Repository] saved User({u.Id}, {u.Name})"); }
    public User? Find(int id){ store.TryGetValue(id, out var u); Console.WriteLine($"[Repository] find({id})"); return u; }
}
Console.WriteLine("=== Repository Demo ===");
var repo = new UserRepository();
repo.Save(new User(1, "Ada")); repo.Save(new User(2, "Lin"));
var found = repo.Find(1);
Console.WriteLine($"Loaded: {found?.Name ?? "none"}");
Console.WriteLine("=== Done ===");
