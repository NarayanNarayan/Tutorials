/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface IImage { void Draw(); }
sealed class RealImage(string path) : IImage { public void Draw() => Console.WriteLine($"Drawing {path}"); public static RealImage Load(string path){ Console.WriteLine($"Loading {path}"); return new RealImage(path); } }
sealed class ImageProxy(string path) : IImage {
    private RealImage? real;
    public void Draw(){ real ??= RealImage.Load(path); real.Draw(); }
}
Console.WriteLine("=== Proxy Demo ===");
IImage thumb = new ImageProxy("hero-banner.png");
Console.WriteLine("Image proxy created");
thumb.Draw(); thumb.Draw();
Console.WriteLine("=== Done ===");
