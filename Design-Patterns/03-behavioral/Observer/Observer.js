/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
class OrderEvents { constructor() { this.subs = []; } subscribe(sub) { this.subs.push(sub); } publish(event) { this.subs.forEach((s) => s.update(event)); } }
class EmailSubscriber { update(event) { console.log(`Email => ${event}`); } }
class SmsSubscriber { update(event) { console.log(`SMS => ${event}`); } }
function main() { console.log("=== Observer Demo ==="); const events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); console.log("=== Done ==="); }
main();
