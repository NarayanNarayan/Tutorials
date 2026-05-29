/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
class LegacyCircle { drawCircle(x, y, r) { console.log(`LegacyCircle(${x},${y},${r})`); } }
class CircleAdapter {
  constructor(legacy, x, y, r) { this.legacy = legacy; this.x = x; this.y = y; this.r = r; }
  draw() { this.legacy.drawCircle(this.x, this.y, this.r); }
}
function main() {
  console.log("=== Adapter Demo ===");
  const cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
  cardAvatar.draw();
  console.log("=== Done ===");
}
main();
