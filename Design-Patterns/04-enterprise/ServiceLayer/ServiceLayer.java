/*
 * ServiceLayer Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Define an application's boundary and set of available operations as a layer of services.
 */
public class ServiceLayer {
static class OrderRepo { void save(int id,double t){ System.out.println("[Repo] saved order "+id); } }
    static class Order { int id; double[] items; Order(int id,double[] it){this.id=id;items=it;}
        double total(){ double s=0; for(double x:items)s+=x; return s; } }
    static class OrderService { OrderRepo repo; OrderService(OrderRepo r){repo=r;}
        void place(Order o){ double t=o.total(); System.out.println("[ServiceLayer] place "+o.id); repo.save(o.id,t);} }
    static void run(){ new OrderService(new OrderRepo()).place(new Order(10,new double[]{9.5,4.0})); }
    public static void main(String[] args) {
        System.out.println("=== ServiceLayer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
