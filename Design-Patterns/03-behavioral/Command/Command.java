/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface Command { void execute(); }
class OrderService { void place(String id){ System.out.println("Placed order " + id); } void cancel(String id){ System.out.println("Cancelled order " + id); } }
class PlaceOrder implements Command { private final OrderService s; private final String id; PlaceOrder(OrderService s, String id){ this.s=s; this.id=id; } public void execute(){ s.place(id); } }
class CancelOrder implements Command { private final OrderService s; private final String id; CancelOrder(OrderService s, String id){ this.s=s; this.id=id; } public void execute(){ s.cancel(id); } }
public class Command { public static void main(String[] args){ System.out.println("=== Command Demo ==="); OrderService service = new OrderService(); java.util.List<Command> queue = java.util.List.of(new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")); for (Command cmd: queue) cmd.execute(); System.out.println("=== Done ==="); } }
