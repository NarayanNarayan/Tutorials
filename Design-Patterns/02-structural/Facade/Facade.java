/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { void arrange(){ System.out.println("Layout arranged"); } }
class PaintEngine { void paint(){ System.out.println("Widgets painted"); } }
class AnimationEngine { void play(){ System.out.println("Intro animation played"); } }
class UiFacade {
    private final LayoutEngine layout = new LayoutEngine(); private final PaintEngine paint = new PaintEngine(); private final AnimationEngine animation = new AnimationEngine();
    void renderHome(){ layout.arrange(); paint.paint(); animation.play(); }
}
public class Facade { public static void main(String[] args){ System.out.println("=== Facade Demo ==="); new UiFacade().renderHome(); System.out.println("=== Done ==="); } }
