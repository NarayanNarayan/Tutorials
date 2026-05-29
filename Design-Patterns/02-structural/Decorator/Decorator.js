/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
class TextView { draw() { return "TextView"; } }
class BorderDecorator { constructor(inner) { this.inner = inner; } draw() { return `${this.inner.draw()} + Border`; } }
class ShadowDecorator { constructor(inner) { this.inner = inner; } draw() { return `${this.inner.draw()} + Shadow`; } }
function main() { console.log("=== Decorator Demo ==="); const card = new ShadowDecorator(new BorderDecorator(new TextView())); console.log(card.draw()); console.log("=== Done ==="); }
main();
