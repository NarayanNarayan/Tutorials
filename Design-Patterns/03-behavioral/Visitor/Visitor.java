/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface EventNode { void accept(EventVisitor v); }
class CreatedEvent implements EventNode { public final String id; CreatedEvent(String id){ this.id=id; } public void accept(EventVisitor v){ v.visit(this); } }
class ShippedEvent implements EventNode { public final String id; ShippedEvent(String id){ this.id=id; } public void accept(EventVisitor v){ v.visit(this); } }
interface EventVisitor { void visit(CreatedEvent e); void visit(ShippedEvent e); }
class LogVisitor implements EventVisitor { public void visit(CreatedEvent e){ System.out.println("[log] created " + e.id); } public void visit(ShippedEvent e){ System.out.println("[log] shipped " + e.id); } }
public class Visitor { public static void main(String[] args){ System.out.println("=== Visitor Demo ==="); java.util.List<EventNode> nodes = java.util.List.of(new CreatedEvent("A-300"), new ShippedEvent("A-300")); EventVisitor log = new LogVisitor(); for (EventNode n: nodes) n.accept(log); System.out.println("=== Done ==="); } }
