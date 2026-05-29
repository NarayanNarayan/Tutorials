/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface CommandAction { execute(): void; }
class OrderService { place(id: string): void { console.log(`Placed order ${id}`); } cancel(id: string): void { console.log(`Cancelled order ${id}`); } }
class PlaceOrder implements CommandAction { constructor(private service: OrderService, private id: string) {} execute(): void { this.service.place(this.id); } }
class CancelOrder implements CommandAction { constructor(private service: OrderService, private id: string) {} execute(): void { this.service.cancel(this.id); } }
function main(): void { console.log("=== Command Demo ==="); const service = new OrderService(); const queue: CommandAction[] = [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")]; queue.forEach((c) => c.execute()); console.log("=== Done ==="); }
main();
