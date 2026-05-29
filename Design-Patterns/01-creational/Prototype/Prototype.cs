/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
class Document
{
    public string Title { get; }
    public List<string> Sections { get; }

    public Document(string title, IEnumerable<string> sections)
    {
        Title = title;
        Sections = sections.ToList();
    }

    public Document Copy() => new(Title, Sections);
    public void AddSection(string section) => Sections.Add(section);
    public void Show() => Console.WriteLine($"{Title} -> [{string.Join(", ", Sections)}]");
}

class DocumentRegistry
{
    private readonly Dictionary<string, Document> templates = new();
    public void Register(string key, Document doc) => templates[key] = doc;
    public Document Create(string key) => templates[key].Copy();
}

Console.WriteLine("=== Prototype Demo ===");
var registry = new DocumentRegistry();
var invoice = new Document("Invoice", new[] { "Header", "Line Items" });
registry.Register("invoice", invoice);
var copy = registry.Create("invoice");
copy.AddSection("Totals");
Console.WriteLine("Template:");
invoice.Show();
Console.WriteLine("Clone:");
copy.Show();
Console.WriteLine("=== Done ===");
