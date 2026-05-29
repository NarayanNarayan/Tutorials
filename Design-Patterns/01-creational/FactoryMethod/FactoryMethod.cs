/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
interface IDocument
{
    void Open();
    string Type();
}

sealed class HtmlDocument : IDocument
{
    public void Open() => Console.WriteLine("[HtmlDocument] Rendering HTML report");
    public string Type() => "HTML";
}

sealed class PdfDocument : IDocument
{
    public void Open() => Console.WriteLine("[PdfDocument] Rendering PDF report");
    public string Type() => "PDF";
}

abstract class DocumentCreator
{
    protected abstract IDocument CreateDocument();
    public void Deliver()
    {
        var doc = CreateDocument();
        Console.WriteLine($"Delivering {doc.Type()} document");
        doc.Open();
    }
}

sealed class WebCreator : DocumentCreator
{
    protected override IDocument CreateDocument() => new HtmlDocument();
}

sealed class PrintCreator : DocumentCreator
{
    protected override IDocument CreateDocument() => new PdfDocument();
}

Console.WriteLine("=== Factory Method Demo ===");
new WebCreator().Deliver();
new PrintCreator().Deliver();
Console.WriteLine("=== Done ===");
