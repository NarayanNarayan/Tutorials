/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface IRenderer { void RenderCircle(float radius); }
sealed class SvgRenderer : IRenderer { public void RenderCircle(float radius) => Console.WriteLine($"SVG circle r={radius}"); }
sealed class CanvasRenderer : IRenderer { public void RenderCircle(float radius) => Console.WriteLine($"Canvas circle r={radius}"); }
sealed class Circle { private readonly IRenderer renderer; private readonly float radius; public Circle(IRenderer renderer, float radius){ this.renderer=renderer; this.radius=radius; } public void Draw()=>renderer.RenderCircle(radius); }
Console.WriteLine("=== Bridge Demo ===");
new Circle(new SvgRenderer(), 10).Draw();
new Circle(new CanvasRenderer(), 10).Draw();
Console.WriteLine("=== Done ===");
