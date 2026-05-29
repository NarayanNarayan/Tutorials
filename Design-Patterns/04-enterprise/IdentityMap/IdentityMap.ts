/*
 * IdentityMap Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Ensure each object loads only once per session by keeping a map of IDs to instances.
 */
class IdentityMap {
  constructor() { this.cache = new Map(); }
  get(key, loader) {
    if (!this.cache.has(key)) { this.cache.set(key, loader()); console.log("[IdentityMap] loaded"); }
    else console.log("[IdentityMap] cache hit");
    return this.cache.get(key);
  }
}
function run(): void {
  const im = new IdentityMap();
  const loader = () => ({ id: 1 });
  const a = im.get("User:1", loader);
  const b = im.get("User:1", loader);
  console.log(`Same instance: ${a === b}`);
}
function main() {
  console.log("=== IdentityMap Demo ===");
  run();
  console.log("=== Done ===");
}
main();
