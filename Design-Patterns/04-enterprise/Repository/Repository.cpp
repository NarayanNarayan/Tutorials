/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
#include <iostream>
#include <map>
#include <optional>
#include <string>
struct User { int id; std::string name; };
struct UserRepository {
    std::map<int, User> store;
    void save(const User& u) { store[u.id] = u; std::cout << "[Repository] saved User(" << u.id << ", " << u.name << ")\n"; }
    std::optional<User> find(int id) const { std::cout << "[Repository] find(" << id << ")\n"; auto it = store.find(id); return it == store.end() ? std::nullopt : std::optional(it->second); }
};
int main() {
    std::cout << "=== Repository Demo ===\n";
    UserRepository repo;
    repo.save({1, "Ada"}); repo.save({2, "Lin"});
    if (auto u = repo.find(1)) std::cout << "Loaded: " << u->name << "\n";
    std::cout << "=== Done ===\n";
}
