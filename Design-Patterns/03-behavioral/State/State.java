/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface OrderState { void next(OrderContext c); String name(); }
class Created implements OrderState { public void next(OrderContext c){ c.setState(new Paid()); } public String name(){ return "Created"; } }
class Paid implements OrderState { public void next(OrderContext c){ c.setState(new Shipped()); } public String name(){ return "Paid"; } }
class Shipped implements OrderState { public void next(OrderContext c){ System.out.println("Already final state"); } public String name(){ return "Shipped"; } }
class OrderContext { private OrderState state = new Created(); void advance(){ System.out.println("State: " + state.name()); state.next(this); } void setState(OrderState s){ state = s; } }
public class State { public static void main(String[] args){ System.out.println("=== State Demo ==="); OrderContext o = new OrderContext(); o.advance(); o.advance(); o.advance(); System.out.println("=== Done ==="); } }
