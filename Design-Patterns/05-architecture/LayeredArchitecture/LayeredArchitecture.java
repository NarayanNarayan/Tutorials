/*
 * LayeredArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Organize code into horizontal layers with strict dependency direction.
 */
public class LayeredArchitecture {
static class DataLayer { String getUser(int i){ return "user-"+i; } }
    static class ServiceLayer { DataLayer data; ServiceLayer(DataLayer d){data=d;}
        String greet(int i){ return "Hello, "+data.getUser(i);} }
    static class PresentationLayer { ServiceLayer svc; PresentationLayer(ServiceLayer s){svc=s;}
        void show(int i){ System.out.println("[Presentation] "+svc.greet(i));} }
    static void run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }
    public static void main(String[] args) {
        System.out.println("=== LayeredArchitecture Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
