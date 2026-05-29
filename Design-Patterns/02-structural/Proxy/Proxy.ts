/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface Image { draw(): void; }
class RealImage implements Image { constructor(private path: string) { console.log(`Loading ${path}`); } draw(): void { console.log(`Drawing ${this.path}`); } }
class ImageProxy implements Image { private real: RealImage | null = null; constructor(private path: string) {} draw(): void { if (!this.real) this.real = new RealImage(this.path); this.real.draw(); } }
function main(): void { console.log("=== Proxy Demo ==="); const thumb: Image = new ImageProxy("hero-banner.png"); console.log("Image proxy created"); thumb.draw(); thumb.draw(); console.log("=== Done ==="); }
main();
