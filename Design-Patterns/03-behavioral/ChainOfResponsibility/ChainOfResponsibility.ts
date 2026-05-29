/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler { private next?: Handler; setNext(next: Handler): Handler { this.next = next; return next; } handle(priority: number, msg: string): void { if (!this.process(priority, msg) && this.next) this.next.handle(priority, msg); } protected abstract process(priority: number, msg: string): boolean; }
class EmailHandler extends Handler { protected process(priority: number, msg: string): boolean { if (priority <= 1) { console.log(`Email: ${msg}`); return true; } return false; } }
class SmsHandler extends Handler { protected process(priority: number, msg: string): boolean { if (priority === 2) { console.log(`SMS: ${msg}`); return true; } return false; } }
class PagerHandler extends Handler { protected process(_: number, msg: string): boolean { console.log(`Pager: ${msg}`); return true; } }
function main(): void { console.log("=== Chain Demo ==="); const root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); console.log("=== Done ==="); }
main();
