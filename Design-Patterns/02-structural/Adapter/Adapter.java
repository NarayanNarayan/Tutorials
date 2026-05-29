/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface Widget { void draw(); }
class LegacyCircle { void drawCircle(int x, int y, int r){ System.out.println("LegacyCircle("+x+","+y+","+r+")"); } }
class CircleAdapter implements Widget {
    private final LegacyCircle legacy; private final int x,y,r;
    CircleAdapter(LegacyCircle legacy, int x, int y, int r){ this.legacy=legacy; this.x=x; this.y=y; this.r=r; }
    public void draw(){ legacy.drawCircle(x,y,r); }
}
public class Adapter {
    public static void main(String[] args){
        System.out.println("=== Adapter Demo ===");
        Widget cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
        cardAvatar.draw();
        System.out.println("=== Done ===");
    }
}
