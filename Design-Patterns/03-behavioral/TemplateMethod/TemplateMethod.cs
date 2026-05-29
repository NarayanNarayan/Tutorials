/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
    public void Send(string user, string text){ Prepare(user); Deliver(text); Audit(user); }
    protected virtual void Prepare(string user) => Console.WriteLine($"Prepare payload for {user}");
    protected abstract void Deliver(string text);
    protected virtual void Audit(string user) => Console.WriteLine($"Audit log for {user}");
}
sealed class EmailPipeline : NotificationPipeline { protected override void Deliver(string text) => Console.WriteLine($"Email => {text}"); }
sealed class SmsPipeline : NotificationPipeline { protected override void Deliver(string text) => Console.WriteLine($"SMS => {text}"); }
Console.WriteLine("=== Template Method Demo ===");
new EmailPipeline().Send("alice", "Order delivered");
new SmsPipeline().Send("bob", "Order delayed");
Console.WriteLine("=== Done ===");
