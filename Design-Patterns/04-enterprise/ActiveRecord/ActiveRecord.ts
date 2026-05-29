/*
 * ActiveRecord Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that wraps a database row and carries both data and access methods.
 */
class User {
  static table = new Map([[1, "Ada"]]);
  constructor(id = 0, name = "") { this.id = id; this.name = name; }
  save() { User.table.set(this.id, this.name); console.log(`[ActiveRecord] save id=${this.id}`); }
  static find(id) { const n = User.table.get(id); console.log(`[ActiveRecord] find(${id})`); return n ? new User(id, n) : null; }
}
function run(): void { const u = new User(2, "Lin"); u.save(); User.find(2); }
function main() {
  console.log("=== ActiveRecord Demo ===");
  run();
  console.log("=== Done ===");
}
main();
