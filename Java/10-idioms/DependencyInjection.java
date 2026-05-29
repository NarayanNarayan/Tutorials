/*
 * Java Idiom: Dependency Injection
 * Supply collaborators via constructor instead of creating them internally.
 */

interface Logger {
    void info(String message);
}

class ConsoleLogger implements Logger {
    public void info(String message) {
        System.out.println("[log] " + message);
    }
}

class OrderRepository {
    void save(String orderId) {
        System.out.println("[repo] saved order " + orderId);
    }
}

class OrderService {
    private final OrderRepository repository;
    private final Logger logger;

    OrderService(OrderRepository repository, Logger logger) {
        this.repository = repository;
        this.logger = logger;
    }

    void placeOrder(String orderId) {
        logger.info("placing order " + orderId);
        repository.save(orderId);
    }
}

public class DependencyInjection {
    public static void main(String[] args) {
        System.out.println("=== Dependency Injection Demo ===");
        OrderService service = new OrderService(new OrderRepository(), new ConsoleLogger());
        service.placeOrder("ORD-42");
        System.out.println("=== Done ===");
    }
}
