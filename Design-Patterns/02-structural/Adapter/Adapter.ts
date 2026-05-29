/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface Widget { draw(): void; }
class LegacyCircle { drawCircle(x: number, y: number, r: number): void { console.log(`LegacyCircle(${x},${y},${r})`); } }
class CircleAdapter implements Widget {
  constructor(private legacy: LegacyCircle, private x: number, private y: number, private r: number) {}
  draw(): void { this.legacy.drawCircle(this.x, this.y, this.r); }
}
function main(): void {
  console.log("=== Adapter Demo ===");
  const cardAvatar: Widget = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
  cardAvatar.draw();
  console.log("=== Done ===");
}
main();
