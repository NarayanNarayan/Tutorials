/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface Renderer { renderCircle(radius: number): void; }
class SvgRenderer implements Renderer { renderCircle(radius: number): void { console.log(`SVG circle r=${radius}`); } }
class CanvasRenderer implements Renderer { renderCircle(radius: number): void { console.log(`Canvas circle r=${radius}`); } }
class Circle { constructor(private renderer: Renderer, private radius: number) {} draw(): void { this.renderer.renderCircle(this.radius); } }
function main(): void { console.log("=== Bridge Demo ==="); new Circle(new SvgRenderer(), 10).draw(); new Circle(new CanvasRenderer(), 10).draw(); console.log("=== Done ==="); }
main();
