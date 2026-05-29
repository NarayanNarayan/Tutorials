/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface IEventNode { void Accept(IEventVisitor visitor); }
sealed class CreatedEvent(string id) : IEventNode { public string Id { get; } = id; public void Accept(IEventVisitor visitor) => visitor.Visit(this); }
sealed class ShippedEvent(string id) : IEventNode { public string Id { get; } = id; public void Accept(IEventVisitor visitor) => visitor.Visit(this); }
interface IEventVisitor { void Visit(CreatedEvent e); void Visit(ShippedEvent e); }
sealed class LogVisitor : IEventVisitor { public void Visit(CreatedEvent e) => Console.WriteLine($"[log] created {e.Id}"); public void Visit(ShippedEvent e) => Console.WriteLine($"[log] shipped {e.Id}"); }
Console.WriteLine("=== Visitor Demo ===");
IEventNode[] nodes = [new CreatedEvent("A-300"), new ShippedEvent("A-300")];
var log = new LogVisitor();
foreach (var n in nodes) n.Accept(log);
Console.WriteLine("=== Done ===");
