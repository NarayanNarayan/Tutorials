/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { arrange(): void { console.log("Layout arranged"); } }
class PaintEngine { paint(): void { console.log("Widgets painted"); } }
class AnimationEngine { play(): void { console.log("Intro animation played"); } }
class UiFacade { private layout = new LayoutEngine(); private paintEngine = new PaintEngine(); private animation = new AnimationEngine(); renderHome(): void { this.layout.arrange(); this.paintEngine.paint(); this.animation.play(); } }
function main(): void { console.log("=== Facade Demo ==="); new UiFacade().renderHome(); console.log("=== Done ==="); }
main();
