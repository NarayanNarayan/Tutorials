---
name: Beyond GoF Patterns Docs
overview: "Extend the tutorials repo with beyond-GoF pattern documentation: new numbered sections under `Design-Patterns/` (one folder per pattern with README + runnable examples in 7 languages), plus language-specific idiom docs and examples in each language track (`Go/`, `Java/`, `C++/`, `TypeScript/`)."
todos:
  - id: scaffold-beyond-gof
    content: Create Design-Patterns/04-11 folder scaffold, beyond-gof-index.md, update root README and architecture.md
    status: completed
  - id: generator-beyond-gof
    content: Build beyond_gof_impls.py + generate_beyond_gof.py for 58 patterns × 7 languages
    status: completed
  - id: phase-enterprise-integration
    content: Implement 04-enterprise (10) + 07-integration (6) patterns with READMEs and runnable examples
    status: completed
  - id: phase-arch-conc-fe
    content: Implement 05-architecture (15) + 06-concurrency (8) + 08-frontend (5) patterns
    status: completed
  - id: phase-grasp-sec-posa
    content: Implement 09-grasp-and-oop (5) + 10-security (3) + 11-posa (6) patterns
    status: completed
  - id: language-idioms
    content: "Idiom markdown done; pending runnable files: Go/19-idioms, Java/10-idioms, C++/11-idioms, TypeScript/16-idioms, Design-Patterns/docs/idioms/python+csharp"
    status: completed
  - id: verify-beyond-gof
    content: Extend smoke-test.sh (auto-discover 81 patterns), run verification, wire generate_beyond_gof index export
    status: completed
isProject: false
---

# Beyond-GoF Patterns — Docs, Examples, and Idioms

## Defaults (questions were skipped)

- **Granularity:** One folder per **individual pattern** (not just category overviews), matching the GoF layout in [`Design-Patterns/01-creational/Singleton/`](Design-Patterns/01-creational/Singleton/).
- **Languages:** Same **7 languages** as GoF (Java, JS, TS, C++, C#, Go, Python), reusing existing tooling ([`DesignPatterns.csproj`](Design-Patterns/DesignPatterns.csproj), [`go.mod`](Design-Patterns/go.mod), [`package.json`](Design-Patterns/package.json)).
- **Doc template:** Extend the existing pattern README format from [`Design-Patterns/01-creational/AbstractFactory/README.md`](Design-Patterns/01-creational/AbstractFactory/README.md) with extra sections: **Relation to GoF**, **Trade-offs**, **Architecture diagram** (mermaid where relevant), **In the Wild**.

## High-Level Layout

```mermaid
flowchart TB
    dp[Design-Patterns]
    gof[01-03 GoF existing]
    ent[04-enterprise]
    arch[05-architecture]
    conc[06-concurrency]
    integ[07-integration]
    fe[08-frontend]
    grasp[09-grasp-and-oop]
    sec[10-security]
    posa[11-posa]
    docs[docs/beyond-gof-index.md]

    dp --> gof
    dp --> ent
    dp --> arch
    dp --> conc
    dp --> integ
    dp --> fe
    dp --> grasp
    dp --> sec
    dp --> posa
    dp --> docs

    langGo[Go/docs/idioms]
    langJava[Java/docs/idioms]
    langCpp[C++/10-idioms]
    langTS[TypeScript/docs/idioms]
```

Each pattern folder:

```
NN-category/PatternName/
├── README.md
├── PatternName.java | .js | .ts | .cpp | .cs | .go | .py
```

**Architectural patterns** that are system-level (Microservices, Clean Architecture, Event-Driven Architecture) still get a folder: README is primary; runnable example is a **minimal in-memory simulation** (e.g. two fake services + gateway routing) rather than a full deployment.

---

## Part A — New `Design-Patterns/` sections (52 patterns)

### [`04-enterprise/`](Design-Patterns/04-enterprise/) — Fowler / PoEAA (10)

| Pattern | Runnable demo theme |
|---------|---------------------|
| Repository | In-memory `UserRepository` over `Map` |
| UnitOfWork | Track entity changes; single `commit()` |
| DataMapper | Separate `UserMapper` from `User` domain |
| ActiveRecord | `User` object with `save()` / `find()` |
| ServiceLayer | `OrderService` orchestrates domain + repo |
| TableDataGateway | One class per table CRUD |
| IdentityMap | Session cache by ID |
| LazyLoad | Proxy collection loads on first access |
| DomainModel | Rich `Order.calculateTotal()` logic |
| TransactionScript | Procedural `ProcessOrderScript` |

### [`05-architecture/`](Design-Patterns/05-architecture/) — System-level (14)

| Pattern | Runnable demo theme |
|---------|---------------------|
| MVC | Model / View / Controller console app |
| MVP | Presenter mediates passive view |
| MVVM | ViewModel binds to mock view |
| LayeredArchitecture | Presentation → Service → Data layers |
| Hexagonal | Ports + adapters (API + in-memory DB) |
| CleanArchitecture | Entities → use cases → gateways |
| Microservices | Two services + HTTP-style fake calls |
| EventDriven | Pub/sub bus between components |
| CQRS | Separate `CommandBus` and `QueryBus` |
| EventSourcing | Append events; rebuild state |
| Saga | Order saga with compensating steps |
| ApiGateway | Single entry routing to backends |
| BFF | Client-specific API aggregation |
| CircuitBreaker | Failures open circuit; half-open retry |
| Bulkhead | Separate thread pools / limits |

### [`06-concurrency/`](Design-Patterns/06-concurrency/) — Parallel & async (8)

| Pattern | Runnable demo theme |
|---------|---------------------|
| ProducerConsumer | Bounded queue + workers |
| ThreadPool | Fixed worker pool processing tasks |
| ReadWriteLock | Multiple readers / exclusive writer |
| FuturePromise | Async result with callback/`then` |
| ActorModel | Mailbox + message dispatch |
| MapReduce | Split/map/reduce on word counts |
| GuardedSuspension | Wait until buffer non-empty |
| ObjectPool | Reuse expensive connection objects |

*(Double-checked locking omitted — covered by GoF Singleton; documented as cross-reference only in [`docs/beyond-gof-index.md`](Design-Patterns/docs/beyond-gof-index.md).)*

### [`07-integration/`](Design-Patterns/07-integration/) — Distributed / migration (6)

| Pattern | Runnable demo theme |
|---------|---------------------|
| AntiCorruptionLayer | Translate legacy DTO → domain |
| StranglerFig | Route % traffic old vs new impl |
| Outbox | DB write + outbox table + publisher |
| IdempotentConsumer | Dedup by message ID |
| RetryWithBackoff | Exponential backoff on failure |
| DatabasePerService | Two services, separate in-memory DBs |

### [`08-frontend/`](Design-Patterns/08-frontend/) — UI / web (5)

| Pattern | Runnable demo theme |
|---------|---------------------|
| FluxRedux | Unidirectional store + reducer + dispatch |
| ContainerPresentational | Smart vs dumb components (console) |
| OptimisticUI | Update UI before async confirm |
| InfiniteScroll | Paginated loader callback |
| RealtimePush | SSE/WebSocket-style event stream mock |

*(Virtual DOM documented in README only — framework-internal, not a standalone runnable pattern.)*

### [`09-grasp-and-oop/`](Design-Patterns/09-grasp-and-oop/) — Principles as patterns (5)

| Pattern | Runnable demo theme |
|---------|---------------------|
| GRASP | Controller + Information Expert example |
| DependencyInjection | Constructor injection of `Logger` |
| InversionOfControl | Framework calls plugin hooks |
| NullObject | `NullLogger` instead of null checks |
| Specification | Composable business rules (`And`/`Or`) |

### [`10-security/`](Design-Patterns/10-security/) — Security (3)

| Pattern | Runnable demo theme |
|---------|---------------------|
| SecureProxy | Auth check before delegate |
| ClaimsBasedIdentity | JWT-like claims object |
| SecretsVault | Vault interface; env/file provider |

### [`11-posa/`](Design-Patterns/11-posa/) — POSA volume 2 (6)

| Pattern | Runnable demo theme |
|---------|---------------------|
| Reactor | Event demux loop |
| Proactor | Async completion handlers |
| ActiveObject | Async method queue on worker |
| Broker | Client ↔ broker ↔ service |
| LeaderFollowers | Leader accepts; followers process |
| HalfSyncHalfAsync | Sync queue handoff to async stage |

**Total new runnable pattern folders: 57** × 7 languages ≈ **399 new source files** + 57 READMEs + 8 category READMEs.

---

## Part B — Language-specific idioms (respective language folders)

No standalone Python/C#/JS language tracks exist — idioms for those languages live under [`Design-Patterns/docs/idioms/`](Design-Patterns/docs/idioms/) with runnable files; Go/Java/C++/TypeScript go in their tracks.

### Go — [`Go/docs/idioms/`](Go/docs/idioms/) + runnable in [`Go/19-idioms/`](Go/19-idioms/)

| File | Content |
|------|---------|
| `FunctionalOptions.md` + `FunctionalOptions.go` | `NewServer(WithPort(8080))` |
| `AcceptInterfacesReturnStructs.md` + example | Extend existing [`InterfaceDesign.go`](Go/05-interfaces/InterfaceDesign.go) link |
| `EmbeddingOverInheritance.md` + example | Link + standalone demo |
| Update [`Go/docs/README.md`](Go/docs/README.md) and [`Go/README.md`](Go/README.md) TOC |

### C++ — [`C++/10-idioms/`](C++/10-idioms/)

| File | Notes |
|------|-------|
| `PIMPL.cpp` + README | New; complements existing [`RAII.cpp`](C++/03-memory/RAII.cpp), [`CRTP.cpp`](C++/09-advanced/CRTP.cpp) |
| `README.md` | Index linking RAII (03-memory), CRTP (09-advanced), PIMPL (10-idioms) |

### Java — [`Java/docs/idioms/`](Java/docs/idioms/) + [`Java/10-idioms/`](Java/10-idioms/)

| File | Content |
|------|---------|
| `DependencyInjection.md` + `DependencyInjection.java` | Manual DI container |
| `TryWithResources.md` + example | RAII-style (link to exceptions if added later) |
| Update [`Java/README.md`](Java/README.md) with section 10 |

### TypeScript / JavaScript — [`TypeScript/docs/idioms/`](TypeScript/docs/idioms/) + [`TypeScript/16-idioms/`](TypeScript/16-idioms/)

| File | Content |
|------|---------|
| `ModulePattern.ts` + `.md` | IIFE / revealing module |
| `AsyncAwaitTAP.ts` + `.md` | Promise/async patterns |
| `DiscriminatedUnionsAsPattern.md` | Cross-link to existing `07-type-narrowing/` |

### Python & C# (no language track) — [`Design-Patterns/docs/idioms/python/`](Design-Patterns/docs/idioms/python/), [`Design-Patterns/docs/idioms/csharp/`](Design-Patterns/docs/idioms/csharp/)

| Language | Examples |
|----------|----------|
| Python | `ContextManagers.py`, `Descriptors.py` |
| C# | `AsyncAwaitTap.cs`, `RecordsAsDtos.cs` |

---

## Part C — Shared documentation updates

| File | Change |
|------|--------|
| [`Design-Patterns/README.md`](Design-Patterns/README.md) | Add sections 04–11 to TOC |
| [`Design-Patterns/docs/architecture.md`](Design-Patterns/docs/architecture.md) | Document new hierarchy, idiom placement rules |
| [`Design-Patterns/docs/beyond-gof-index.md`](Design-Patterns/docs/beyond-gof-index.md) | **New** — master table: pattern → category → GoF overlap → library examples |
| [`Design-Patterns/docs/real-world-usage.md`](Design-Patterns/docs/real-world-usage.md) | Append beyond-GoF library references |
| [`Design-Patterns/scripts/smoke-test.sh`](Design-Patterns/scripts/smoke-test.sh) | Extend `PATTERNS` array for all new examples |
| [`Design-Patterns/_experiment/`](Design-Patterns/_experiment/) | Add `beyond_gof_impls.py` + builder (mirror GoF generator) |

### README template (each pattern)

1. Intent, Problem/Solution, Structure (mermaid)
2. When to Use / When Not to Use
3. **Relation to GoF** (if any)
4. **In the Wild** (concrete APIs)
5. **Trade-offs**
6. Run commands (7 languages)
7. Language comparison notes

---

## Implementation Phases

```mermaid
flowchart LR
    p1[Phase1_Scaffold_04_07]
    p2[Phase2_05_06_08]
    p3[Phase3_09_10_11]
    p4[Phase4_LanguageIdioms]
    p5[Phase5_SmokeTest_Links]
    p1 --> p2 --> p3 --> p4 --> p5
```

| Phase | Deliverable |
|-------|-------------|
| **1** | Folder scaffold, `beyond-gof-index.md`, category READMEs, **04-enterprise** + **07-integration** (16 patterns × 7 langs) |
| **2** | **05-architecture** + **06-concurrency** + **08-frontend** (27 patterns) |
| **3** | **09-grasp-and-oop** + **10-security** + **11-posa** (14 patterns) |
| **4** | Language idiom docs + runnable files in Go/Java/C++/TS + Python/C# under `Design-Patterns/docs/idioms/` |
| **5** | Update all cross-links; extend smoke test; verify available runtimes |

---

## Generator Strategy

Reuse the proven GoF pipeline:

1. Add pattern builders to [`Design-Patterns/_experiment/beyond_gof_impls.py`](Design-Patterns/_experiment/beyond_gof_impls.py) (clean demos, **no catalog padding** — lesson learned from GoF generator).
2. Extend [`generate_patterns.py`](Design-Patterns/_experiment/generate_patterns.py) to accept `BEYOND_GOF_PATTERNS` map.
3. Category READMEs and pattern READMEs generated from shared `BEYOND_META` dict (like existing `META` in [`generate_patterns.py`](Design-Patterns/_experiment/generate_patterns.py)).

---

## Out of Scope

- Full microservice deployment (Docker/K8s) — simulations only
- Rust idioms (no Rust track)
- PSQL-specific patterns
- Duplicate GoF implementations

## Success Criteria

- **57 beyond-GoF pattern folders**, each with README + 7 runnable files
- **Language idioms** in Go, Java, C++, TypeScript tracks + Python/C# under `Design-Patterns/docs/idioms/`
- Master index at [`docs/beyond-gof-index.md`](Design-Patterns/docs/beyond-gof-index.md)
- Smoke test passes for all new examples on available runtimes (Python, Node, C++, TS minimum)
