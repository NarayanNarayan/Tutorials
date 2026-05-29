/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface IOrderState { void Next(OrderContext c); string Name(); }
sealed class Created : IOrderState { public void Next(OrderContext c) => c.State = new Paid(); public string Name() => "Created"; }
sealed class Paid : IOrderState { public void Next(OrderContext c) => c.State = new Shipped(); public string Name() => "Paid"; }
sealed class Shipped : IOrderState { public void Next(OrderContext c) => Console.WriteLine("Already final state"); public string Name() => "Shipped"; }
sealed class OrderContext { public IOrderState State { get; set; } = new Created(); public void Advance(){ Console.WriteLine($"State: {State.Name()}"); State.Next(this); } }
Console.WriteLine("=== State Demo ===");
var order = new OrderContext(); order.Advance(); order.Advance(); order.Advance();
Console.WriteLine("=== Done ===");
