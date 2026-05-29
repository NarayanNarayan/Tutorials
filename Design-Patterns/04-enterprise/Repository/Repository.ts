/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
class User { constructor(public id: number, public name: string) {} toString(): string { return `User(${this.id}, ${this.name})`; } }
class UserRepository {
  private store = new Map<number, User>();
  save(user: User): void { this.store.set(user.id, user); console.log(`[Repository] saved ${user}`); }
  find(id: number): User | undefined { const u = this.store.get(id); console.log(`[Repository] find(${id}) -> ${u}`); return u; }
}
function main(): void {
  console.log("=== Repository Demo ===");
  const repo = new UserRepository();
  repo.save(new User(1, "Ada"));
  repo.save(new User(2, "Lin"));
  const found = repo.find(1);
  console.log(`Loaded: ${found ? found.name : "none"}`);
  console.log("=== Done ===");
}
main();
