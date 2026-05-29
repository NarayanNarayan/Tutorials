/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
interface IWidget { void Render(int depth); }
sealed class Button(string name) : IWidget { public void Render(int depth) => Console.WriteLine($"{new string(' ', depth * 2)}- Button:{name}"); }
sealed class Panel(string name) : IWidget {
    private readonly List<IWidget> children = [];
    public void Add(IWidget child) => children.Add(child);
    public void Render(int depth){ Console.WriteLine($"{new string(' ', depth * 2)}+ Panel:{name}"); foreach (var c in children) c.Render(depth + 1); }
}
Console.WriteLine("=== Composite Demo ===");
var root = new Panel("Dashboard"); root.Add(new Button("Refresh")); var toolbar = new Panel("Toolbar"); toolbar.Add(new Button("Save")); toolbar.Add(new Button("Export")); root.Add(toolbar); root.Render(0);
Console.WriteLine("=== Done ===");
