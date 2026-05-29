/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface Image { void draw(); }
class RealImage implements Image { private final String path; RealImage(String path){ this.path=path; System.out.println("Loading " + path); } public void draw(){ System.out.println("Drawing " + path); } }
class ImageProxy implements Image {
    private final String path; private RealImage real;
    ImageProxy(String path){ this.path=path; }
    public void draw(){ if (real == null) real = new RealImage(path); real.draw(); }
}
public class Proxy { public static void main(String[] args){ System.out.println("=== Proxy Demo ==="); Image thumb = new ImageProxy("hero-banner.png"); System.out.println("Image proxy created"); thumb.draw(); thumb.draw(); System.out.println("=== Done ==="); } }
