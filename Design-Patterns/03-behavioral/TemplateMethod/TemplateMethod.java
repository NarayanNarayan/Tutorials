/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
    public final void send(String user, String text){ prepare(user); deliver(text); audit(user); }
    protected void prepare(String user){ System.out.println("Prepare payload for " + user); }
    protected abstract void deliver(String text);
    protected void audit(String user){ System.out.println("Audit log for " + user); }
}
class EmailPipeline extends NotificationPipeline { protected void deliver(String text){ System.out.println("Email => " + text); } }
class SmsPipeline extends NotificationPipeline { protected void deliver(String text){ System.out.println("SMS => " + text); } }
public class TemplateMethod { public static void main(String[] args){ System.out.println("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); System.out.println("=== Done ==="); } }
