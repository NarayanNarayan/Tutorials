/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
class IconFactory { constructor() { this.cache = new Map(); } get(glyph, color) { const key = `${glyph}:${color}`; if (!this.cache.has(key)) this.cache.set(key, { glyph, color }); return this.cache.get(key); } cached() { return this.cache.size; } }
function main() { console.log("=== Flyweight Demo ==="); const f = new IconFactory(); for (let i = 0; i < 5; i += 1) { const s = f.get("bell", "blue"); console.log(`Notification ${i} uses ${s.glyph}/${s.color}`); } console.log("Cached styles:", f.cached()); console.log("=== Done ==="); }
main();
