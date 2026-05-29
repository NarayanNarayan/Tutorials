# Dependency Injection

Supply dependencies from outside rather than constructing them inside a class.

## Problem

Classes that `new` their collaborators are hard to test and tightly coupled.

## Solution

```java
public class OrderService {
    private final OrderRepository repo;
    private final PaymentGateway payments;

    public OrderService(OrderRepository repo, PaymentGateway payments) {
        this.repo = repo;
        this.payments = payments;
    }
}
```

## In the Wild

- **Spring**: `@Autowired`, constructor injection
- **Jakarta CDI**: `@Inject`
- **Dagger**: compile-time DI graph

## Relation to GoF

Implements **Inversion of Control**; reduces need for **Singleton**.

See: [`../../10-idioms/DependencyInjection.java`](../../10-idioms/DependencyInjection.java), [Design-Patterns/09-grasp-and-oop/DependencyInjection/](../../Design-Patterns/09-grasp-and-oop/DependencyInjection/)
