/*
 * DataMapper Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Move data between domain objects and database while keeping them independent.
 */
class User { constructor(id, name) { this.id=id; this.name=name; } }
const UserMapper = {
  db: new Map([[1, ["Ada", "Lovelace"]]]),
  toDomain(id) {
    const row = this.db.get(id); if (!row) return null;
    const u = new User(id, row.join(" ")); console.log(`[Mapper] to_domain(${id})`); return u;
  },
  insert(u) { this.db.set(u.id, u.name.split(" ")); console.log(`[Mapper] insert(${u.id})`); }
};
function run(): void { const u = UserMapper.toDomain(1); if (u) UserMapper.insert(u); }
function main() {
  console.log("=== DataMapper Demo ===");
  run();
  console.log("=== Done ===");
}
main();
