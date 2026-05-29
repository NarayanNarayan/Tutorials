/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
sealed class OrderBacklog : IEnumerable<string> {
    private readonly List<string> ids = [];
    public void Add(string id) => ids.Add(id);
    public IEnumerator<string> GetEnumerator() => ids.GetEnumerator();
    System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() => GetEnumerator();
}
Console.WriteLine("=== Iterator Demo ===");
var backlog = new OrderBacklog(); backlog.Add("A-101"); backlog.Add("A-102"); backlog.Add("A-103");
foreach (var id in backlog) Console.WriteLine($"Dispatch {id}");
Console.WriteLine("=== Done ===");
