/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
interface Mediator { void notify(String sender, String event); }
class OrderMediator implements Mediator {
    public void notify(String sender, String event){
        if (sender.equals("Payment") && event.equals("confirmed")) System.out.println("Notify Warehouse to pack");
        if (sender.equals("Warehouse") && event.equals("packed")) System.out.println("Notify Customer via Email");
    }
}
class PaymentService { private final Mediator m; PaymentService(Mediator m){this.m=m;} void confirm(){ System.out.println("Payment confirmed"); m.notify("Payment","confirmed"); } }
class WarehouseService { private final Mediator m; WarehouseService(Mediator m){this.m=m;} void packed(){ System.out.println("Warehouse packed order"); m.notify("Warehouse","packed"); } }
public class Mediator { public static void main(String[] args){ System.out.println("=== Mediator Demo ==="); OrderMediator m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); System.out.println("=== Done ==="); } }
