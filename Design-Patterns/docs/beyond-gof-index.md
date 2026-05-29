# Beyond GoF Patterns — Master Index

Patterns outside the classic **Gang of Four 23**. Each has a dedicated folder with README, runnable examples in 7 languages, and **In the Wild** library references.

## Categories

| Section | Focus | Patterns |
|---------|-------|----------|
| [04-enterprise](../04-enterprise/) | Fowler / PoEAA persistence & domain | 10 |
| [05-architecture](../05-architecture/) | System structure & distributed design | 15 |
| [06-concurrency](../06-concurrency/) | Parallel & async coordination | 8 |
| [07-integration](../07-integration/) | Migration & distributed messaging | 6 |
| [08-frontend](../08-frontend/) | UI state & web client patterns | 5 |
| [09-grasp-and-oop](../09-grasp-and-oop/) | Responsibility & composition principles | 5 |
| [10-security](../10-security/) | Auth, claims, secrets | 3 |
| [11-posa](../11-posa/) | Pattern-Oriented Software Architecture | 6 |

**Total: 58 patterns** (+ 23 GoF in `01`–`03` = **81 patterns** in this track)

---

## 04 — Enterprise Application Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Repository](../04-enterprise/Repository/) | Facade over data access | Spring Data `JpaRepository`, Django ORM |
| [Unit of Work](../04-enterprise/UnitOfWork/) | Complements Repository | EF Core `DbContext`, Hibernate Session |
| [Data Mapper](../04-enterprise/DataMapper/) | Separates domain from DB | MyBatis, Dapper |
| [Active Record](../04-enterprise/ActiveRecord/) | Anemic vs rich model trade-off | Rails ActiveRecord, Laravel Eloquent |
| [Service Layer](../04-enterprise/ServiceLayer/) | Facade for use cases | Spring `@Service`, NestJS services |
| [Table Data Gateway](../04-enterprise/TableDataGateway/) | One class per table | Legacy JDBC row gateways |
| [Identity Map](../04-enterprise/IdentityMap/) | Session cache | Hibernate first-level cache |
| [Lazy Load](../04-enterprise/LazyLoad/) | Extends GoF Proxy | Hibernate lazy associations |
| [Domain Model](../04-enterprise/DomainModel/) | Rich domain objects | DDD aggregates |
| [Transaction Script](../04-enterprise/TransactionScript/) | Procedural alternative to Domain Model | Simple CRUD scripts |

## 05 — Architecture Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [MVC](../05-architecture/MVC/) | Observer between Model and View | Spring MVC, Django MTV |
| [MVP](../05-architecture/MVP/) | Passive View variant | Android presenters |
| [MVVM](../05-architecture/MVVM/) | Data binding | WPF, Vue, Angular |
| [Layered Architecture](../05-architecture/LayeredArchitecture/) | Tier separation | N-tier enterprise apps |
| [Hexagonal](../05-architecture/Hexagonal/) | Ports & Adapters | NestJS modules, Alistair Cockburn |
| [Clean Architecture](../05-architecture/CleanArchitecture/) | Dependency rule inward | Uncle Bob layers |
| [Microservices](../05-architecture/Microservices/) | Distributed Facade | Kubernetes services |
| [Event Driven](../05-architecture/EventDriven/) | Extends Observer | Kafka, RabbitMQ |
| [CQRS](../05-architecture/CQRS/) | Splits Command (GoF) from Query | MediatR, Axon |
| [Event Sourcing](../05-architecture/EventSourcing/) | Memento at scale | EventStoreDB |
| [Saga](../05-architecture/Saga/) | Distributed transaction | Temporal, Axon Saga |
| [Api Gateway](../05-architecture/ApiGateway/) | Facade for microservices | Kong, AWS API Gateway |
| [BFF](../05-architecture/BFF/) | Per-client Facade | GraphQL BFF |
| [Circuit Breaker](../05-architecture/CircuitBreaker/) | Resilience wrapper | Resilience4j, Polly |
| [Bulkhead](../05-architecture/Bulkhead/) | Isolation like Flyweight pools | Hystrix thread pools |

## 06 — Concurrency Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Producer Consumer](../06-concurrency/ProducerConsumer/) | Classic concurrent idiom | `java.util.concurrent`, Go channels |
| [Thread Pool](../06-concurrency/ThreadPool/) | Object Pool for threads | `ExecutorService`, Tokio |
| [Read Write Lock](../06-concurrency/ReadWriteLock/) | Reader-writer variant | `ReadWriteLock`, `sync.RWMutex` |
| [Future Promise](../06-concurrency/FuturePromise/) | Async result handle | `CompletableFuture`, Promises |
| [Actor Model](../06-concurrency/ActorModel/) | Message-passing isolation | Akka, Erlang OTP |
| [Map Reduce](../06-concurrency/MapReduce/) | Divide and conquer | Hadoop, Spark |
| [Guarded Suspension](../06-concurrency/GuardedSuspension/) | Condition-based wait | Monitor pattern |
| [Object Pool](../06-concurrency/ObjectPool/) | Reuse expensive objects | JDBC connection pools |

## 07 — Integration Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Anti Corruption Layer](../07-integration/AntiCorruptionLayer/) | Adapter at bounded context | DDD context mapping |
| [Strangler Fig](../07-integration/StranglerFig/) | Gradual Adapter replacement | Legacy migration |
| [Outbox](../07-integration/Outbox/) | Reliable event publish | Debezium, transactional outbox |
| [Idempotent Consumer](../07-integration/IdempotentConsumer/) | Safe retry handling | Kafka idempotent consumers |
| [Retry With Backoff](../07-integration/RetryWithBackoff/) | Resilience policy | Polly, resilience4j-retry |
| [Database Per Service](../07-integration/DatabasePerService/) | Microservice data isolation | Per-service PostgreSQL |

## 08 — Frontend Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Flux Redux](../08-frontend/FluxRedux/) | Mediator + Observer | Redux, Zustand |
| [Container Presentational](../08-frontend/ContainerPresentational/) | Separation of concerns | React smart/dumb components |
| [Optimistic UI](../08-frontend/OptimisticUI/) | UX over sync Observer | Apollo Client, React Query |
| [Infinite Scroll](../08-frontend/InfiniteScroll/) | Iterator for UI | Intersection Observer APIs |
| [Realtime Push](../08-frontend/RealtimePush/) | Observer over network | WebSockets, SSE |

## 09 — GRASP and OOP Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [GRASP](../09-grasp-and-oop/GRASP/) | Responsibility assignment | Information Expert, Controller |
| [Dependency Injection](../09-grasp-and-oop/DependencyInjection/) | Inversion of control | Spring DI, .NET DI |
| [Inversion of Control](../09-grasp-and-oop/InversionOfControl/) | Hollywood Principle | Spring, ASP.NET Core |
| [Null Object](../09-grasp-and-oop/NullObject/) | Avoid null checks | `NullObject` in Apache Commons |
| [Specification](../09-grasp-and-oop/Specification/) | Composable business rules | Domain-Driven Design specs |

## 10 — Security Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Secure Proxy](../10-security/SecureProxy/) | Protection Proxy | API gateways, auth middleware |
| [Claims Based Identity](../10-security/ClaimsBasedIdentity/) | Token identity model | JWT, OpenID Connect |
| [Secrets Vault](../10-security/SecretsVault/) | Facade for secrets | HashiCorp Vault, AWS Secrets Manager |

## 11 — POSA Patterns

| Pattern | GoF relation | Key libraries |
|---------|--------------|---------------|
| [Reactor](../11-posa/Reactor/) | Event demultiplexing | Netty, libevent, Node event loop |
| [Proactor](../11-posa/Proactor/) | Async completion | Windows IOCP, Boost.Asio |
| [Active Object](../11-posa/ActiveObject/) | Async method dispatch | CORBA, Akka actors |
| [Broker](../11-posa/Broker/) | Location transparency | gRPC, CORBA ORB |
| [Leader Followers](../11-posa/LeaderFollowers/) | Thread pool variant | Web server thread models |
| [Half Sync Half Async](../11-posa/HalfSyncHalfAsync/) | Layered concurrency | Network stack layers |

---

## Language-Specific Idioms

Idioms live in **language tracks** (not cross-language folders):

| Language | Location |
|----------|----------|
| Go | [Go/docs/idioms/](../../Go/docs/idioms/) + [Go/19-idioms/](../../Go/19-idioms/) |
| Java | [Java/docs/idioms/](../../Java/docs/idioms/) + [Java/10-idioms/](../../Java/10-idioms/) |
| C++ | [C++/11-idioms/](../../C++/11-idioms/) (+ RAII, CRTP in existing sections) |
| TypeScript | [TypeScript/docs/idioms/](../../TypeScript/docs/idioms/) + [TypeScript/16-idioms/](../../TypeScript/16-idioms/) |
| Python | [Design-Patterns/docs/idioms/python/](idioms/python/) |
| C# | [Design-Patterns/docs/idioms/csharp/](idioms/csharp/) |

## Overlap with GoF

| Beyond-GoF | Related GoF |
|------------|-------------|
| Lazy Load, Secure Proxy | Proxy |
| CQRS Command side | Command |
| Event Driven, Flux/Redux | Observer |
| Api Gateway, BFF, Service Layer | Facade |
| Anti Corruption Layer | Adapter |
| Object Pool, Thread Pool | Flyweight (shared resources) |
| Circuit Breaker | Decorator / Proxy wrapper |

See also: [real-world-usage.md](real-world-usage.md) | [architecture.md](architecture.md)
