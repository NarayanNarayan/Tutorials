/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface IWidget { void Draw(); }
sealed class LegacyCircle { public void DrawCircle(int x, int y, int r) => Console.WriteLine($"LegacyCircle({x},{y},{r})"); }
sealed class CircleAdapter : IWidget {
    private readonly LegacyCircle legacy; private readonly int x, y, r;
    public CircleAdapter(LegacyCircle legacy, int x, int y, int r){ this.legacy = legacy; this.x = x; this.y = y; this.r = r; }
    public void Draw() => legacy.DrawCircle(x, y, r);
}
Console.WriteLine("=== Adapter Demo ===");
IWidget cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
cardAvatar.Draw();
Console.WriteLine("=== Done ===");
