/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface Subscriber { void update(String event); }
class EmailSubscriber implements Subscriber { public void update(String event){ System.out.println("Email => " + event); } }
class SmsSubscriber implements Subscriber { public void update(String event){ System.out.println("SMS => " + event); } }
class OrderEvents {
    private final java.util.List<Subscriber> subs = new java.util.ArrayList<>();
    void subscribe(Subscriber s){ subs.add(s); }
    void publish(String event){ for (Subscriber s: subs) s.update(event); }
}
public class Observer { public static void main(String[] args){ System.out.println("=== Observer Demo ==="); OrderEvents events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); System.out.println("=== Done ==="); } }
