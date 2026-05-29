/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
class IconStyle { final String glyph; final String color; IconStyle(String glyph, String color){ this.glyph=glyph; this.color=color; } }
class IconFactory {
    private final java.util.Map<String, IconStyle> cache = new java.util.HashMap<>();
    IconStyle get(String glyph, String color){ return cache.computeIfAbsent(glyph + ":" + color, k -> new IconStyle(glyph, color)); }
    int cached(){ return cache.size(); }
}
public class Flyweight {
    public static void main(String[] args){
        System.out.println("=== Flyweight Demo ===");
        IconFactory f = new IconFactory();
        for (int i = 0; i < 5; i++) { IconStyle s = f.get("bell", "blue"); System.out.println("Notification " + i + " uses " + s.glyph + "/" + s.color); }
        System.out.println("Cached styles: " + f.cached());
        System.out.println("=== Done ===");
    }
}
