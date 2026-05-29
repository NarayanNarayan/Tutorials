/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
class Handler { setNext(next) { this.next = next; return next; } handle(priority, msg) { if (!this.process(priority, msg) && this.next) this.next.handle(priority, msg); } process() { return false; } }
class EmailHandler extends Handler { process(priority, msg) { if (priority <= 1) { console.log(`Email: ${msg}`); return true; } return false; } }
class SmsHandler extends Handler { process(priority, msg) { if (priority === 2) { console.log(`SMS: ${msg}`); return true; } return false; } }
class PagerHandler extends Handler { process(_, msg) { console.log(`Pager: ${msg}`); return true; } }
function main() { console.log("=== Chain Demo ==="); const root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); console.log("=== Done ==="); }
main();
