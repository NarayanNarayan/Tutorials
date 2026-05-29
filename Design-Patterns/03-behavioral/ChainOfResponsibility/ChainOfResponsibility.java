/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler { private Handler next; Handler setNext(Handler h){ next=h; return h; } void handle(int priority, String msg){ if (!process(priority, msg) && next != null) next.handle(priority, msg); } abstract boolean process(int priority, String msg); }
class EmailHandler extends Handler { boolean process(int p, String m){ if (p <= 1){ System.out.println("Email: " + m); return true; } return false; } }
class SmsHandler extends Handler { boolean process(int p, String m){ if (p == 2){ System.out.println("SMS: " + m); return true; } return false; } }
class PagerHandler extends Handler { boolean process(int p, String m){ System.out.println("Pager: " + m); return true; } }
public class ChainOfResponsibility { public static void main(String[] args){ System.out.println("=== Chain Demo ==="); Handler root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); System.out.println("=== Done ==="); } }
