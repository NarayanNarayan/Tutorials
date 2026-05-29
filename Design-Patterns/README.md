# Design Patterns Tutorial — Complete Guide

Cross-language Gang of Four (GoF) design patterns with runnable examples in **Java**, **JavaScript**, **TypeScript**, **C++**, **C#**, **Go**, and **Python**, plus real-world library references.

## Table of Contents

### [01 — Creational](01-creational/)
1. [Singleton](01-creational/Singleton/) — one shared instance
2. [Factory Method](01-creational/FactoryMethod/) — subclass decides product type
3. [Abstract Factory](01-creational/AbstractFactory/) — families of related products
4. [Builder](01-creational/Builder/) — step-by-step complex construction
5. [Prototype](01-creational/Prototype/) — clone existing instances

### [02 — Structural](02-structural/)
6. [Adapter](02-structural/Adapter/) — wrap incompatible interfaces
7. [Bridge](02-structural/Bridge/) — decouple abstraction from implementation
8. [Composite](02-structural/Composite/) — tree structures with uniform API
9. [Decorator](02-structural/Decorator/) — add behavior dynamically
10. [Facade](02-structural/Facade/) — simplified subsystem entry point
11. [Flyweight](02-structural/Flyweight/) — share intrinsic state
12. [Proxy](02-structural/Proxy/) — control access to another object

### [03 — Behavioral](03-behavioral/)
13. [Chain of Responsibility](03-behavioral/ChainOfResponsibility/) — handler chain
14. [Command](03-behavioral/Command/) — encapsulate requests with undo
15. [Interpreter](03-behavioral/Interpreter/) — grammar and evaluation
16. [Iterator](03-behavioral/Iterator/) — sequential collection access
17. [Mediator](03-behavioral/Mediator/) — centralized object coordination
18. [Memento](03-behavioral/Memento/) — capture and restore state
19. [Observer](03-behavioral/Observer/) — publish/subscribe notifications
20. [State](03-behavioral/State/) — behavior changes with internal state
21. [Strategy](03-behavioral/Strategy/) — interchangeable algorithms
22. [Template Method](03-behavioral/TemplateMethod/) — algorithm skeleton with hooks
23. [Visitor](03-behavioral/Visitor/) — operations on object structures

### Beyond GoF — [Master Index](docs/beyond-gof-index.md)

#### [04 — Enterprise](04-enterprise/) — Fowler / PoEAA
Repository, UnitOfWork, DataMapper, ActiveRecord, ServiceLayer, TableDataGateway, IdentityMap, LazyLoad, DomainModel, TransactionScript

#### [05 — Architecture](05-architecture/)
MVC, MVP, MVVM, LayeredArchitecture, Hexagonal, CleanArchitecture, Microservices, EventDriven, CQRS, EventSourcing, Saga, ApiGateway, BFF, CircuitBreaker, Bulkhead

#### [06 — Concurrency](06-concurrency/)
ProducerConsumer, ThreadPool, ReadWriteLock, FuturePromise, ActorModel, MapReduce, GuardedSuspension, ObjectPool

#### [07 — Integration](07-integration/)
AntiCorruptionLayer, StranglerFig, Outbox, IdempotentConsumer, RetryWithBackoff, DatabasePerService

#### [08 — Frontend](08-frontend/)
FluxRedux, ContainerPresentational, OptimisticUI, InfiniteScroll, RealtimePush

#### [09 — GRASP & OOP](09-grasp-and-oop/)
GRASP, DependencyInjection, InversionOfControl, NullObject, Specification

#### [10 — Security](10-security/)
SecureProxy, ClaimsBasedIdentity, SecretsVault

#### [11 — POSA](11-posa/)
Reactor, Proactor, ActiveObject, Broker, LeaderFollowers, HalfSyncHalfAsync

## How to Navigate

1. Pick a pattern from the table above.
2. Open the pattern folder — seven language files sit side by side.
3. Read the pattern `README.md` for intent, structure, and **In the Wild** library examples.
4. Run the language you prefer using the commands below.

See also: [Real-World Usage Index](docs/real-world-usage.md) | [Beyond GoF Index](docs/beyond-gof-index.md) | [Architecture](docs/architecture.md)

## Prerequisites

| Language | Requirement |
|----------|-------------|
| Java | JDK 17+ |
| JavaScript | Node.js 18+ |
| TypeScript | Node.js 18+ (`npm install` in this folder) |
| C++ | g++ with C++17 support |
| C# | .NET 8 SDK |
| Go | Go 1.21+ |
| Python | Python 3.11+ |

## How to Run Examples

Navigate to a pattern folder (e.g. `01-creational/Singleton/`) and run:

```bash
# Java
javac Singleton.java && java Singleton

# JavaScript
node Singleton.js

# TypeScript (from Design-Patterns root after npm install)
npx tsx 01-creational/Singleton/Singleton.ts

# C++
g++ -std=c++17 -o demo Singleton.cpp && ./demo

# C# (from Design-Patterns root)
dotnet run --project DesignPatterns.csproj -p:PatternFile=01-creational/Singleton/Singleton.cs
# or: ./scripts/run-cs.sh 01-creational/Singleton/Singleton.cs

# Go
go run Singleton.go

# Python
python3 Singleton.py
```

## Learning Path

1. **GoF Creational** — object creation decoupling (Singleton → Prototype)
2. **GoF Structural** — composition and wrapping (Adapter → Proxy)
3. **GoF Behavioral** — communication and responsibility (Chain of Responsibility → Visitor)
4. **Enterprise** — persistence and domain (Repository → Unit of Work)
5. **Architecture** — system design (Layered → Hexagonal → Microservices)
6. **Concurrency & Integration** — async and distributed patterns
7. **Language idioms** — see [beyond-gof-index](docs/beyond-gof-index.md#language-specific-idioms)

## Quick Reference

| Category | Focus |
|----------|-------|
| Creational | Who creates objects and how |
| Structural | How objects compose and wrap each other |
| Behavioral | How objects communicate and distribute responsibility |

## Best Practices

- Prefer **composition over inheritance** when patterns overlap (Strategy vs State).
- Use **dependency injection** instead of Singleton in large applications.
- Match the pattern to the problem — avoid pattern fever.
- Compare implementations across languages to learn idiomatic alternatives (e.g. Go functional options vs Builder).

## Additional Resources

- [Refactoring.Guru — Design Patterns](https://refactoring.guru/design-patterns)
- [GoF Book](https://en.wikipedia.org/wiki/Design_Patterns) — original catalog
- [Source Making — Design Patterns](https://sourcemaking.com/design_patterns)

Happy Learning!
