/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
  send(user: string, text: string): void { this.prepare(user); this.deliver(text); this.audit(user); }
  protected prepare(user: string): void { console.log(`Prepare payload for ${user}`); }
  protected abstract deliver(text: string): void;
  protected audit(user: string): void { console.log(`Audit log for ${user}`); }
}
class EmailPipeline extends NotificationPipeline { protected deliver(text: string): void { console.log(`Email => ${text}`); } }
class SmsPipeline extends NotificationPipeline { protected deliver(text: string): void { console.log(`SMS => ${text}`); } }
function main(): void { console.log("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); console.log("=== Done ==="); }
main();
