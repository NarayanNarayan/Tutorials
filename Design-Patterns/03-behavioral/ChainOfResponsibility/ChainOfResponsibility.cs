/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler {
    private Handler? next;
    public Handler SetNext(Handler n){ next = n; return n; }
    public void Handle(int priority, string msg){ if (!Process(priority, msg)) next?.Handle(priority, msg); }
    protected abstract bool Process(int priority, string msg);
}
sealed class EmailHandler : Handler { protected override bool Process(int p, string m){ if (p <= 1){ Console.WriteLine($"Email: {m}"); return true; } return false; } }
sealed class SmsHandler : Handler { protected override bool Process(int p, string m){ if (p == 2){ Console.WriteLine($"SMS: {m}"); return true; } return false; } }
sealed class PagerHandler : Handler { protected override bool Process(int p, string m){ Console.WriteLine($"Pager: {m}"); return true; } }
Console.WriteLine("=== Chain Demo ===");
var root = new EmailHandler(); root.SetNext(new SmsHandler()).SetNext(new PagerHandler()); root.Handle(1, "Order shipped"); root.Handle(2, "Payment delayed"); root.Handle(3, "Warehouse outage");
Console.WriteLine("=== Done ===");
