/*
 * CQRS Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate read models (queries) from write models (commands).
 */
class CommandBus { dispatch(cmd, data) { console.log(`[CommandBus] ${cmd}`, data); } }
class QueryBus { ask(q, key) { console.log(`[QueryBus] ${q} key=${key}`); return { name: "Ada" }; } }
function run(): void {
  new CommandBus().dispatch("CreateUser", { id: 1 });
  console.log("Result:", new QueryBus().ask("GetUser", "1"));
}
function main() {
  console.log("=== CQRS Demo ===");
  run();
  console.log("=== Done ===");
}
main();
