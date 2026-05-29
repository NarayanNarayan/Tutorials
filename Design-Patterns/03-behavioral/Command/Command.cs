/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface ICommandAction { void Execute(); }
sealed class OrderService { public void Place(string id) => Console.WriteLine($"Placed order {id}"); public void Cancel(string id) => Console.WriteLine($"Cancelled order {id}"); }
sealed class PlaceOrder(OrderService service, string id) : ICommandAction { public void Execute() => service.Place(id); }
sealed class CancelOrder(OrderService service, string id) : ICommandAction { public void Execute() => service.Cancel(id); }
Console.WriteLine("=== Command Demo ===");
var service = new OrderService();
ICommandAction[] queue = [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")];
foreach (var command in queue) command.Execute();
Console.WriteLine("=== Done ===");
