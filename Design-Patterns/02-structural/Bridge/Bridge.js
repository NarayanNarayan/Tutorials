/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
class SvgRenderer { renderCircle(radius) { console.log(`SVG circle r=${radius}`); } }
class CanvasRenderer { renderCircle(radius) { console.log(`Canvas circle r=${radius}`); } }
class Circle { constructor(renderer, radius) { this.renderer = renderer; this.radius = radius; } draw() { this.renderer.renderCircle(this.radius); } }
function main() { console.log("=== Bridge Demo ==="); new Circle(new SvgRenderer(), 10).draw(); new Circle(new CanvasRenderer(), 10).draw(); console.log("=== Done ==="); }
main();
