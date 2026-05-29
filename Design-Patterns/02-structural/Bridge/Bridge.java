/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface Renderer { void renderCircle(float radius); }
class SvgRenderer implements Renderer { public void renderCircle(float radius){ System.out.println("SVG circle r=" + radius); } }
class CanvasRenderer implements Renderer { public void renderCircle(float radius){ System.out.println("Canvas circle r=" + radius); } }
abstract class Shape { protected final Renderer renderer; protected Shape(Renderer r){ renderer=r; } abstract void draw(); }
class Circle extends Shape { private final float radius; Circle(Renderer r,float radius){ super(r); this.radius=radius; } void draw(){ renderer.renderCircle(radius); } }
public class Bridge {
    public static void main(String[] args){
        System.out.println("=== Bridge Demo ===");
        new Circle(new SvgRenderer(), 10).draw();
        new Circle(new CanvasRenderer(), 10).draw();
        System.out.println("=== Done ===");
    }
}
