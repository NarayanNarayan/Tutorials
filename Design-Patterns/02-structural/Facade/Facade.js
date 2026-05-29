/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { arrange() { console.log("Layout arranged"); } }
class PaintEngine { paint() { console.log("Widgets painted"); } }
class AnimationEngine { play() { console.log("Intro animation played"); } }
class UiFacade { constructor() { this.layout = new LayoutEngine(); this.paintEngine = new PaintEngine(); this.animation = new AnimationEngine(); } renderHome() { this.layout.arrange(); this.paintEngine.paint(); this.animation.play(); } }
function main() { console.log("=== Facade Demo ==="); new UiFacade().renderHome(); console.log("=== Done ==="); }
main();
