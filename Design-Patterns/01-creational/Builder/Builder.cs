/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
class Document
{
    public string Title { get; set; } = "Untitled";
    public string Author { get; set; } = "Anonymous";
    public bool IncludeToc { get; set; }
    public bool IncludeIndex { get; set; }

    public void Summary() =>
        Console.WriteLine($"Document{{title='{Title}', author='{Author}', toc={IncludeToc}, index={IncludeIndex}}}");
}

class DocumentBuilder
{
    private readonly Document doc = new();
    public DocumentBuilder Title(string t) { doc.Title = t; return this; }
    public DocumentBuilder Author(string a) { doc.Author = a; return this; }
    public DocumentBuilder WithToc() { doc.IncludeToc = true; return this; }
    public DocumentBuilder WithIndex() { doc.IncludeIndex = true; return this; }
    public Document Build() => doc;
}

Console.WriteLine("=== Builder Demo ===");
new DocumentBuilder()
    .Title("Design Patterns Guide")
    .Author("GoF Team")
    .WithToc()
    .WithIndex()
    .Build()
    .Summary();
new DocumentBuilder().Title("Draft Notes").Build().Summary();
Console.WriteLine("=== Done ===");
