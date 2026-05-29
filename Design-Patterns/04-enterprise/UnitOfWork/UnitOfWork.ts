/*
 * UnitOfWork Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Track changes to objects during a business transaction and commit atomically.
 */
class User { constructor(id, name) { this.id=id; this.name=name; } }
class UnitOfWork {
  constructor() { this.new_=[]; this.dirty=[]; }
  registerNew(u) { this.new_.push(u); console.log(`[UoW] new ${u.id}`); }
  registerDirty(u) { this.dirty.push(u); console.log(`[UoW] dirty ${u.id}`); }
  commit() { console.log(`[UoW] commit ${this.new_.length} new, ${this.dirty.length} dirty`); this.new_=[]; this.dirty=[]; }
}
function run(): void { const uow=new UnitOfWork(); const u=new User(1,"Ada"); uow.registerNew(u); u.name="Augusta"; uow.registerDirty(u); uow.commit(); }
function main() {
  console.log("=== UnitOfWork Demo ===");
  run();
  console.log("=== Done ===");
}
main();
