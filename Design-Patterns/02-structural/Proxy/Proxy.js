/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
class RealImage { constructor(path) { this.path = path; console.log(`Loading ${path}`); } draw() { console.log(`Drawing ${this.path}`); } }
class ImageProxy { constructor(path) { this.path = path; this.real = null; } draw() { if (!this.real) this.real = new RealImage(this.path); this.real.draw(); } }
function main() { console.log("=== Proxy Demo ==="); const thumb = new ImageProxy("hero-banner.png"); console.log("Image proxy created"); thumb.draw(); thumb.draw(); console.log("=== Done ==="); }
main();
