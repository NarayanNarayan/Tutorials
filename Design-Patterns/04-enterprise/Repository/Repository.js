/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
class User { constructor(id, name) { this.id = id; this.name = name; } toString() { return `User(${this.id}, ${this.name})`; } }
class UserRepository {
  constructor() { this.store = new Map(); }
  save(user) { this.store.set(user.id, user); console.log(`[Repository] saved ${user}`); }
  find(id) { const u = this.store.get(id); console.log(`[Repository] find(${id}) -> ${u}`); return u; }
}
function main() {
  console.log("=== Repository Demo ===");
  const repo = new UserRepository();
  repo.save(new User(1, "Ada"));
  repo.save(new User(2, "Lin"));
  const found = repo.find(1);
  console.log(`Loaded: ${found ? found.name : "none"}`);
  console.log("=== Done ===");
}
main();
