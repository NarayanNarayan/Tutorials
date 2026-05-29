/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
sealed record IconStyle(string Glyph, string Color);
sealed class IconFactory {
    private readonly Dictionary<string, IconStyle> cache = [];
    public IconStyle Get(string glyph, string color){ var key = $"{glyph}:{color}"; if (!cache.TryGetValue(key, out var style)){ style = new IconStyle(glyph, color); cache[key] = style; } return style; }
    public int Cached() => cache.Count;
}
Console.WriteLine("=== Flyweight Demo ===");
var f = new IconFactory();
for (var i = 0; i < 5; i++){ var style = f.Get("bell", "blue"); Console.WriteLine($"Notification {i} uses {style.Glyph}/{style.Color}"); }
Console.WriteLine($"Cached styles: {f.Cached()}");
Console.WriteLine("=== Done ===");
