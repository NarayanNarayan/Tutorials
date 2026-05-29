/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface Subscriber { update(event: string): void; }
class EmailSubscriber implements Subscriber { update(event: string): void { console.log(`Email => ${event}`); } }
class SmsSubscriber implements Subscriber { update(event: string): void { console.log(`SMS => ${event}`); } }
class OrderEvents {
  private subs: Subscriber[] = [];
  subscribe(sub: Subscriber): void { this.subs.push(sub); }
  publish(event: string): void { this.subs.forEach((s) => s.update(event)); }
}
function main(): void { console.log("=== Observer Demo ==="); const events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); console.log("=== Done ==="); }
main();
