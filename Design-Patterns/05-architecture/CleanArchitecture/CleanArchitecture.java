/*
 * CleanArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Dependency rule: source code dependencies point inward toward entities.
 */
public class CleanArchitecture {
static class OrderEntity { int id; OrderEntity(int i){id=i;} }
    static class OrderGateway { void save(OrderEntity o){ System.out.println("[Gateway] persisted "+o.id); } }
    static class PlaceOrderUseCase { OrderGateway gw; PlaceOrderUseCase(OrderGateway g){gw=g;}
        void execute(int id){ System.out.println("[UseCase] place "+id); gw.save(new OrderEntity(id));} }
    static void run(){ new PlaceOrderUseCase(new OrderGateway()).execute(5); }
    public static void main(String[] args) {
        System.out.println("=== CleanArchitecture Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
