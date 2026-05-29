/*
 * ClaimsBasedIdentity Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Represent identity and permissions as a set of claims rather than roles only.
 */
class ClaimsIdentity {
  constructor(claims) { this.claims = claims; }
  hasRole(role) { return this.claims.role === role; }
}
function run(): void {
  const user = new ClaimsIdentity({ sub: "user-1", role: "admin", scope: "orders:write" });
  console.log(`[Claims] sub=${user.claims.sub} admin=${user.hasRole("admin")}`);
}
function main() {
  console.log("=== ClaimsBasedIdentity Demo ===");
  run();
  console.log("=== Done ===");
}
main();
