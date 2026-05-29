/*
 * TableDataGateway Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that acts as a Gateway to a database table, holding CRUD SQL.
 */
const UsersGateway = {
  rows: new Map(),
  insert(id, name) { this.rows.set(id, name); console.log(`[Gateway] INSERT ${id}`); },
  select(id) { const v = this.rows.get(id); console.log(`[Gateway] SELECT ${id}`); return v; },
  delete(id) { this.rows.delete(id); console.log(`[Gateway] DELETE ${id}`); }
};
function run(): void { UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }
function main() {
  console.log("=== TableDataGateway Demo ===");
  run();
  console.log("=== Done ===");
}
main();
