/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
class NotificationPipeline {
  send(user, text) { this.prepare(user); this.deliver(text); this.audit(user); }
  prepare(user) { console.log(`Prepare payload for ${user}`); }
  deliver() { throw new Error("override deliver"); }
  audit(user) { console.log(`Audit log for ${user}`); }
}
class EmailPipeline extends NotificationPipeline { deliver(text) { console.log(`Email => ${text}`); } }
class SmsPipeline extends NotificationPipeline { deliver(text) { console.log(`SMS => ${text}`); } }
function main() { console.log("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); console.log("=== Done ==="); }
main();
