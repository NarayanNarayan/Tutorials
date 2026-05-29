/*
 * ApiGateway Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Single entry point routing client requests to appropriate backend services.
 */
class ApiGateway {
  route(path) {
    const out = path.startsWith("/users") ? "users-service" : path.startsWith("/orders") ? "orders-service" : "404";
    console.log(`[Gateway] ${path} -> ${out}`); return out;
  }
}
function run(): void { const gw = new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }
function main() {
  console.log("=== ApiGateway Demo ===");
  run();
  console.log("=== Done ===");
}
main();
