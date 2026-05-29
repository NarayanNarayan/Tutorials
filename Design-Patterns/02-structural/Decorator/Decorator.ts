/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
interface Widget { draw(): string; }
class TextView implements Widget { draw(): string { return "TextView"; } }
class BorderDecorator implements Widget { constructor(private inner: Widget) {} draw(): string { return `${this.inner.draw()} + Border`; } }
class ShadowDecorator implements Widget { constructor(private inner: Widget) {} draw(): string { return `${this.inner.draw()} + Shadow`; } }
function main(): void { console.log("=== Decorator Demo ==="); const card: Widget = new ShadowDecorator(new BorderDecorator(new TextView())); console.log(card.draw()); console.log("=== Done ==="); }
main();
