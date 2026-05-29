/*
 * MVC Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate user interaction (Controller), presentation (View), and data (Model).
 */
public class MVC {
static class OrderModel { double total; void add(double v){ total+=v; } }
    static class OrderView { void render(double t){ System.out.printf("[View] total=$%.2f%n",t); } }
    static class OrderController { OrderModel m; OrderView v;
        OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
        void addItem(double x){ m.add(x); v.render(m.total);} }
    static void run(){ new OrderController(new OrderModel(),new OrderView()).addItem(25); }
    public static void main(String[] args) {
        System.out.println("=== MVC Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
