# Design Patterns Tutorial Architecture

## Overview

The `Design-Patterns/` track is a **cross-language** curriculum: each GoF pattern lives in its own folder with seven runnable implementations and a README linking to real library usage.

## Folder Map

| Folder | Responsibility |
|--------|----------------|
| `01-creational/` … `03-behavioral/` | Gang of Four patterns (23) |
| `04-enterprise/` … `11-posa/` | Beyond-GoF patterns (58) |
| `docs/` | Architecture, real-world usage, beyond-GoF index, language idioms (Python/C#) |
| `scripts/` | Helper scripts (`run-cs.sh`) |
| `_experiment/` | Pattern generator scripts (regenerate via `_build_pattern_impls.py`) |

## Pattern Folder Structure

```
NN-category/PatternName/
├── README.md           # Intent, UML, when to use, library examples
├── PatternName.java
├── PatternName.js
├── PatternName.ts
├── PatternName.cpp
├── PatternName.cs
├── PatternName.go
└── PatternName.py
```

## File Conventions

- Block comment header: pattern name, category, theme, intent
- Self-contained runnable file — no shared library between examples
- Console output with labeled demo sections
- Domain themes for consistency across languages:
  - **Creational**: AppConfig / Document templates
  - **Structural**: UI widgets and shapes
  - **Behavioral**: Notifications and order workflows

## Tooling

| File | Purpose |
|------|---------|
| `package.json` + `tsconfig.json` | TypeScript examples via `npx tsx` |
| `go.mod` | Go module for `go run` |
| `DesignPatterns.csproj` | C# project; compile one file via `-p:PatternFile=...` |

### C# Single-File Run

The csproj disables default compile items and includes only the file passed via MSBuild property:

```bash
dotnet run --project DesignPatterns.csproj -p:PatternFile=01-creational/Singleton/Singleton.cs
```

## Learning Path

```mermaid
flowchart LR
    creational[01_creational]
    structural[02_structural]
    behavioral[03_behavioral]
    creational --> structural --> behavioral
```

1. Start with **Singleton** and **Factory Method** — most common in production code.
2. Learn **Adapter**, **Decorator**, **Facade** — frequent in frameworks and middleware.
3. Finish with **Observer**, **Strategy**, **Command** — event-driven and policy systems.

## Beyond-GoF Sections (04–11)

| Section | Patterns | Source |
|---------|----------|--------|
| `04-enterprise` | 10 | Fowler PoEAA |
| `05-architecture` | 15 | MVC, microservices, resilience |
| `06-concurrency` | 8 | Parallel & async |
| `07-integration` | 6 | Distributed & migration |
| `08-frontend` | 5 | UI state & web |
| `09-grasp-and-oop` | 5 | GRASP, DI, Specification |
| `10-security` | 3 | Auth & secrets |
| `11-posa` | 6 | Reactor, Proactor, etc. |

Regenerate beyond-GoF files:

```bash
cd Design-Patterns/_experiment
python3 beyond_gof_build.py && python3 generate_beyond_gof.py
```

## Language Idiom Placement

| Track | Idiom location |
|-------|----------------|
| Go | `Go/docs/idioms/`, `Go/19-idioms/` |
| Java | `Java/docs/idioms/`, `Java/10-idioms/` |
| C++ | `C++/11-idioms/` (+ RAII in `03-memory`, CRTP in `09-advanced`) |
| TypeScript | `TypeScript/docs/idioms/`, `TypeScript/16-idioms/` |
| Python, C# | `Design-Patterns/docs/idioms/python/`, `csharp/` |

## Relationship to Language Tracks

| Track | Link |
|-------|------|
| C++ | Former `DesignPatterns.cpp` migrated here; stub remains in `C++/09-advanced/` |
| Go | Idiomatic notes in `Go/docs/design-patterns.md`; GoF code lives here |
| TypeScript | Type-level patterns in `TypeScript/`; runtime GoF patterns here |
| Java | No separate Java design-patterns section — this track is canonical |

## Regenerating Examples

Implementation source lives in `_experiment/pattern_impls.py`, built by `_build_pattern_impls.py`:

```bash
cd Design-Patterns/_experiment
python3 _build_pattern_impls.py
python3 generate_patterns.py
```
