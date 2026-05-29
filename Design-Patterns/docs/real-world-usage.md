# Real-World Design Pattern Usage

Master index of Gang of Four patterns as they appear in popular libraries and frameworks. Each pattern folder also has an **In the Wild** section with more detail.

## Index

| Pattern | Libraries & APIs |
|---------|------------------|
| **Singleton** | Java `Runtime.getRuntime()`; Spring `@Scope("singleton")`; Python `logging.getLogger()`; Go `sync.Once`; Node module cache |
| **Factory Method** | `DocumentBuilderFactory.newInstance()`; React `createElement()`; SQLAlchemy engine/session factories; C++ `std::make_unique` |
| **Abstract Factory** | JDBC driver families (`Connection`, `Statement`); .NET `DbProviderFactory`; Qt widget style sets |
| **Builder** | Lombok `@Builder`; `StringBuilder`; Go functional options (`WithPort`, `WithTimeout`); FluentValidation; Pandas method chaining |
| **Prototype** | Java `Cloneable`; JS `structuredClone()` / `Object.create()`; C# `MemberwiseClone()`; Python `copy.deepcopy()` |
| **Adapter** | Java `InputStreamReader`; Python `io.TextIOWrapper`; ORM row-to-entity mappers; legacy API wrappers |
| **Bridge** | JDBC abstraction + driver impl; React Native JS-native bridge; .NET `ILogger` + logging providers |
| **Composite** | React component trees; Java Swing `JTree`; DOM node hierarchy; filesystem file/folder APIs |
| **Decorator** | Java I/O streams (`BufferedInputStream`); Python `@decorator`; Express/Koa middleware; Java Stream wrappers |
| **Facade** | Python `requests`; Java SLF4J; `axios`; Django ORM high-level query API |
| **Flyweight** | Java String intern pool; `Integer.valueOf` cache; game sprite/tile pools; shared CSS class definitions |
| **Proxy** | Java dynamic proxies; Hibernate lazy loading; JS `Proxy`; C# `DispatchProxy` / Castle DynamicProxy |
| **Chain of Responsibility** | Servlet `FilterChain`; Express middleware pipeline; ASP.NET Core middleware (`UseAuthentication`, etc.) |
| **Command** | Swing `Action`; CQRS command handlers (MediatR, Axon); Android menu actions; job queue tasks |
| **Interpreter** | Regex engines; SQL parser AST evaluation; CSS selector engines; template expression evaluators |
| **Iterator** | C++ STL iterators; Java `Iterable`/`Iterator`; Python `__iter__`; C# `IEnumerable<T>`; JS `Symbol.iterator` |
| **Mediator** | Redux store; MediatR; Spring `ApplicationEventPublisher`; chat room / event bus architectures |
| **Memento** | Git commits; editor undo stacks; game save/load checkpoints; snapshot-based rollback |
| **Observer** | RxJS Observables; Node `EventEmitter`; Java `PropertyChangeListener`; Vue/React reactive systems |
| **State** | React `useReducer`; XState; TCP connection state machine; order/workflow state enums |
| **Strategy** | Java `Comparator`; Python `sorted(key=...)`; C++ custom comparators; pluggable auth hash strategies |
| **Template Method** | JUnit `setUp`/`tearDown`; `HttpServlet.service()`; Django class-based view hooks |
| **Visitor** | ESLint rule visitors; Java `Files.walkFileTree` + `FileVisitor`; compiler AST passes (Clang, Babel) |

## By Ecosystem

### Java / JVM

- **Spring**: Singleton scope, Factory beans, Observer (`ApplicationEventPublisher`), Template Method (lifecycle callbacks), Proxy (AOP)
- **JDBC**: Abstract Factory + Bridge across drivers
- **Java I/O**: Decorator stack (`InputStream` wrappers)
- **Swing/AWT**: Composite (component trees), Command (`Action`)

### JavaScript / TypeScript

- **React**: Factory Method (`createElement`), Composite (component tree), Observer (state updates), State (`useReducer`)
- **Node.js**: Singleton (module cache), Observer (`EventEmitter`), Chain of Responsibility (middleware)
- **RxJS**: Observer + Iterator fusion

### C++ / Systems

- **STL**: Iterator, Strategy (comparators), Factory (`make_unique`/`make_shared`)
- **RAII**: Related to Scope Guard; often paired with Proxy/Facade for resource management

### Go

- **Standard library**: Iterator (`iter` package Go 1.23+), Functional options (Builder idiom), Interface segregation (Strategy/Adapter)
- **HTTP**: Handler chain resembles Chain of Responsibility

### Python

- **Standard library**: Decorator syntax, Iterator protocol, Facade (`requests` third-party)
- **Django**: MTV uses Facade-like ORM; class-based views use Template Method

### .NET

- **ASP.NET Core**: Middleware pipeline (Chain of Responsibility), DI lifetimes (Singleton)
- **MediatR**: Mediator + Command patterns
- **Entity Framework**: Proxy for lazy loading

## When Patterns Overlap

| Pair | Distinction |
|------|-------------|
| Strategy vs State | State objects know transitions; strategies are independent |
| Bridge vs Adapter | Bridge designed upfront; Adapter retrofits incompatibility |
| Decorator vs Proxy | Decorator adds behavior; Proxy controls access |
| Factory Method vs Abstract Factory | One product vs product families |

## Further Reading

- Pattern READMEs in each folder under `01-creational/`, `02-structural/`, `03-behavioral/`
- [Refactoring.Guru](https://refactoring.guru/design-patterns) — visual catalog with language examples
