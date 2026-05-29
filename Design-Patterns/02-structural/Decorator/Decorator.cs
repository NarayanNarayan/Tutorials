/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
interface IWidget { string Draw(); }
sealed class TextView : IWidget { public string Draw() => "TextView"; }
sealed class BorderDecorator(IWidget inner) : IWidget { public string Draw() => $"{inner.Draw()} + Border"; }
sealed class ShadowDecorator(IWidget inner) : IWidget { public string Draw() => $"{inner.Draw()} + Shadow"; }
Console.WriteLine("=== Decorator Demo ===");
IWidget card = new ShadowDecorator(new BorderDecorator(new TextView()));
Console.WriteLine(card.Draw());
Console.WriteLine("=== Done ===");
