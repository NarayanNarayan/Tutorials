/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
interface IButton { void Render(); }
interface IToolbar { void Show(); }

interface IUIFactory
{
    IButton CreateButton();
    IToolbar CreateToolbar();
}

sealed class LightThemeFactory : IUIFactory
{
    public IButton CreateButton() => new LightButton();
    public IToolbar CreateToolbar() => new LightToolbar();
}

sealed class DarkThemeFactory : IUIFactory
{
    public IButton CreateButton() => new DarkButton();
    public IToolbar CreateToolbar() => new DarkToolbar();
}

sealed class LightButton : IButton { public void Render() => Console.WriteLine("[LightButton] Primary action"); }
sealed class DarkButton : IButton { public void Render() => Console.WriteLine("[DarkButton] Primary action"); }
sealed class LightToolbar : IToolbar { public void Show() => Console.WriteLine("[LightToolbar] Save | Export"); }
sealed class DarkToolbar : IToolbar { public void Show() => Console.WriteLine("[DarkToolbar] Save | Export"); }

class DocumentEditor
{
    private readonly IButton button;
    private readonly IToolbar toolbar;
    public DocumentEditor(IUIFactory factory)
    {
        button = factory.CreateButton();
        toolbar = factory.CreateToolbar();
    }
    public void Paint()
    {
        Console.WriteLine("--- Document Editor ---");
        toolbar.Show();
        button.Render();
    }
}

Console.WriteLine("=== Abstract Factory Demo ===");
new DocumentEditor(new LightThemeFactory()).Paint();
new DocumentEditor(new DarkThemeFactory()).Paint();
Console.WriteLine("=== Done ===");
