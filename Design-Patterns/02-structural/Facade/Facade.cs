/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
sealed class LayoutEngine { public void Arrange() => Console.WriteLine("Layout arranged"); }
sealed class PaintEngine { public void Paint() => Console.WriteLine("Widgets painted"); }
sealed class AnimationEngine { public void Play() => Console.WriteLine("Intro animation played"); }
sealed class UiFacade { private readonly LayoutEngine l = new(); private readonly PaintEngine p = new(); private readonly AnimationEngine a = new(); public void RenderHome(){ l.Arrange(); p.Paint(); a.Play(); } }
Console.WriteLine("=== Facade Demo ==="); new UiFacade().RenderHome(); Console.WriteLine("=== Done ===");
