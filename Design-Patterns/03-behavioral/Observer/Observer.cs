/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface ISubscriber { void Update(string @event); }
sealed class EmailSubscriber : ISubscriber { public void Update(string @event) => Console.WriteLine($"Email => {@event}"); }
sealed class SmsSubscriber : ISubscriber { public void Update(string @event) => Console.WriteLine($"SMS => {@event}"); }
sealed class OrderEvents {
    private readonly List<ISubscriber> subs = [];
    public void Subscribe(ISubscriber s) => subs.Add(s);
    public void Publish(string @event){ foreach (var s in subs) s.Update(@event); }
}
Console.WriteLine("=== Observer Demo ===");
var events = new OrderEvents(); events.Subscribe(new EmailSubscriber()); events.Subscribe(new SmsSubscriber()); events.Publish("Order A-200 shipped");
Console.WriteLine("=== Done ===");
