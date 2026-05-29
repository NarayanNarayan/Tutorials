#!/usr/bin/env python3
"""Generate all Design Patterns tutorial files (23 patterns × 7 languages)."""

from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

PATTERNS = {
    "01-creational": [
        ("Singleton", "creational"),
        ("FactoryMethod", "creational"),
        ("AbstractFactory", "creational"),
        ("Builder", "creational"),
        ("Prototype", "creational"),
    ],
    "02-structural": [
        ("Adapter", "structural"),
        ("Bridge", "structural"),
        ("Composite", "structural"),
        ("Decorator", "structural"),
        ("Facade", "structural"),
        ("Flyweight", "structural"),
        ("Proxy", "structural"),
    ],
    "03-behavioral": [
        ("ChainOfResponsibility", "behavioral"),
        ("Command", "behavioral"),
        ("Interpreter", "behavioral"),
        ("Iterator", "behavioral"),
        ("Mediator", "behavioral"),
        ("Memento", "behavioral"),
        ("Observer", "behavioral"),
        ("State", "behavioral"),
        ("Strategy", "behavioral"),
        ("TemplateMethod", "behavioral"),
        ("Visitor", "behavioral"),
    ],
}

# Pattern metadata for READMEs
META = {
    "Singleton": {
        "intent": "Ensure a class has only one instance and provide global access to it.",
        "problem": "Multiple instances of config/loggers cause inconsistent state.",
        "solution": "Hide constructor; expose static accessor returning the sole instance.",
        "when_use": "Shared resources: config, connection pools, loggers, caches.",
        "when_not": "Makes testing harder; prefer dependency injection in large apps.",
        "libraries": [
            ("Java", "`Runtime.getRuntime()`, Spring `@Scope(\"singleton\")`"),
            ("Python", "`logging.getLogger()` module-level singleton"),
            ("Go", "`sync.Once` for lazy initialization"),
            ("Node.js", "Module cache — `require()` returns same instance"),
            ("C#", "`Lazy<T>`, DI container singleton lifetime"),
        ],
        "compare": "Go idiomatically uses package-level vars; Python uses modules as singletons.",
    },
    "FactoryMethod": {
        "intent": "Define an interface for creating objects; let subclasses decide which class to instantiate.",
        "problem": "Client code should not depend on concrete product types.",
        "solution": "Creator declares factory method; concrete creators return specific products.",
        "when_use": "Framework hooks, plugin systems, transport/email/SMS selection.",
        "when_not": "Only one product type ever exists.",
        "libraries": [
            ("Java", "`DocumentBuilderFactory.newInstance()`"),
            ("React", "`React.createElement(type, props)`"),
            ("Python", "SQLAlchemy session/engine factories"),
            ("C++", "`std::make_unique<T>()` as simple factory"),
        ],
        "compare": "JavaScript often uses plain functions returning objects instead of class hierarchies.",
    },
    "AbstractFactory": {
        "intent": "Provide an interface for creating families of related objects without specifying concrete classes.",
        "problem": "UI themes or DB drivers need coordinated product families.",
        "solution": "Abstract factory interface with methods per product; concrete factories return matching sets.",
        "when_use": "Themed UI kits, cross-platform widget sets, JDBC driver families.",
        "when_not": "Products are unrelated or only one family is needed.",
        "libraries": [
            ("Java", "JDBC `Connection`, `Statement`, `ResultSet` from one driver"),
            (".NET", "`DbProviderFactory` → connection + command family"),
            ("Qt", "Widget style factories for platform themes"),
        ],
        "compare": "Abstract Factory is Factory Method applied to product families.",
    },
    "Builder": {
        "intent": "Separate construction of a complex object from its representation.",
        "problem": "Constructors with many optional parameters become unreadable.",
        "solution": "Step-by-step builder accumulates parts; director optional.",
        "when_use": "HTTP requests, SQL queries, config objects with many options.",
        "when_not": "Simple objects with few fields — use constructors or literals.",
        "libraries": [
            ("Java", "Lombok `@Builder`, `StringBuilder`"),
            ("Go", "Functional options: `NewServer(WithPort(8080))`"),
            ("Python", "Pandas method chaining, `requests` session builder patterns"),
            ("C#", "`StringBuilder`, FluentValidation rule builders"),
        ],
        "compare": "Go favors functional options over classic Builder classes.",
    },
    "Prototype": {
        "intent": "Create new objects by copying an existing instance (prototype).",
        "problem": "Object creation is expensive or configuration is complex to repeat.",
        "solution": "Clone method copies state; client uses prototype registry.",
        "when_use": "Document templates, game entity spawning, deep-copy configs.",
        "when_not": "Shallow copy causes shared-mutable-state bugs.",
        "libraries": [
            ("Java", "`Cloneable` / copy constructors"),
            ("JavaScript", "`structuredClone()`, `Object.create()`"),
            ("C#", "`MemberwiseClone()`, `ICloneable`"),
            ("Python", "`copy.copy()` / `copy.deepcopy()`"),
        ],
        "compare": "JavaScript prototypal inheritance is a language feature, not this pattern.",
    },
    "Adapter": {
        "intent": "Convert one interface into another that clients expect.",
        "problem": "Legacy or third-party API does not match your interface.",
        "solution": "Wrapper implements target interface; delegates to adaptee.",
        "when_use": "Integrating legacy JSON APIs, stream wrappers, ORM adapters.",
        "when_not": "You control both interfaces — refactor instead.",
        "libraries": [
            ("Java", "`InputStreamReader` adapts bytes → chars"),
            ("Python", "`io.TextIOWrapper` adapts binary → text"),
            ("Database", "ORM adapters mapping rows to domain objects"),
        ],
        "compare": "Object adapter (composition) preferred over class adapter (inheritance).",
    },
    "Bridge": {
        "intent": "Decouple abstraction from implementation so both vary independently.",
        "problem": "Cartesian explosion of shape×renderer subclasses.",
        "solution": "Abstraction holds implementation interface; concrete pairs compose freely.",
        "when_use": "Cross-platform rendering, JDBC drivers, logging backends.",
        "when_not": "Only one implementation will ever exist.",
        "libraries": [
            ("JDBC", "Connection abstraction + driver implementation"),
            ("React Native", "JS bridge to native UI components"),
            (".NET", "Logging providers (`ILogger` + sinks)"),
        ],
        "compare": "Bridge is planned upfront; Adapter retrofits incompatible interfaces.",
    },
    "Composite": {
        "intent": "Compose objects into tree structures; treat individual and groups uniformly.",
        "problem": "Client must distinguish files from folders inconsistently.",
        "solution": "Component interface with leaf and composite implementations.",
        "when_use": "File trees, UI component hierarchies, org charts.",
        "when_not": "Flat collections with no nesting.",
        "libraries": [
            ("React", "Component trees — `<div><span/></div>`"),
            ("Java", "Swing `JTree`, `Composite` in AWT"),
            ("DOM", "Nodes — elements contain child elements"),
        ],
        "compare": "Composite enables recursive algorithms on entire subtrees.",
    },
    "Decorator": {
        "intent": "Attach additional responsibilities to objects dynamically.",
        "problem": "Subclass explosion for every feature combination.",
        "solution": "Wrapper implements same interface; forwards calls adding behavior.",
        "when_use": "I/O streams, middleware, logging/retry/caching layers.",
        "when_not": "Order of wrappers matters and becomes confusing.",
        "libraries": [
            ("Java", "`BufferedInputStream` wraps `FileInputStream`"),
            ("Python", "`@decorator` syntax for functions"),
            ("Express", "Middleware chain decorates request/response"),
        ],
        "compare": "Python function decorators are syntactic sugar for this pattern.",
    },
    "Facade": {
        "intent": "Provide a unified high-level interface to a complex subsystem.",
        "problem": "Clients depend on many subsystem classes.",
        "solution": "Facade delegates to subsystem; client uses one entry point.",
        "when_use": "Checkout flows, library wrappers, API gateways.",
        "when_not": "Every client needs fine-grained subsystem control.",
        "libraries": [
            ("Python", "`requests` hides sockets, SSL, encoding"),
            ("Java", "SLF4J facade over Log4j/Logback"),
            ("Frontend", "`axios` simplifies XMLHttpRequest/fetch"),
        ],
        "compare": "Facade reduces coupling; it does not add new behavior.",
    },
    "Flyweight": {
        "intent": "Share intrinsic state among many fine-grained objects to save memory.",
        "problem": "Thousands of similar objects duplicate immutable data.",
        "solution": "Factory/cache returns shared flyweight; extrinsic state passed in.",
        "when_use": "Text glyphs, game tiles, CSS classes, string interning.",
        "when_not": "Objects are mostly unique mutable state.",
        "libraries": [
            ("Java", "String intern pool, `Integer.valueOf` cache"),
            ("Games", "Tile/sprite pools in engines"),
            ("CSS", "Shared class definitions across elements"),
        ],
        "compare": "Separate intrinsic (shared) from extrinsic (context) state carefully.",
    },
    "Proxy": {
        "intent": "Provide a surrogate controlling access to another object.",
        "problem": "Expensive creation, remote access, or access control needed.",
        "solution": "Proxy implements same interface; adds lazy load, caching, or security.",
        "when_use": "Lazy loading ORM entities, virtual proxies, protection proxies.",
        "when_not": "Direct access is always cheap and safe.",
        "libraries": [
            ("Java", "Dynamic proxies, Hibernate lazy associations"),
            ("JavaScript", "`Proxy` built-in for meta-programming"),
            ("C#", "`DispatchProxy`, Castle DynamicProxy"),
        ],
        "compare": "JS `Proxy` is language-level; classic GoF proxy is a wrapper class.",
    },
    "ChainOfResponsibility": {
        "intent": "Pass requests along a chain of handlers until one handles it.",
        "problem": "Sender should not know which object processes the request.",
        "solution": "Each handler has `next`; processes or forwards.",
        "when_use": "Middleware, servlet filters, event bubbling, approval workflows.",
        "when_not": "Exactly one handler must always run — use Strategy.",
        "libraries": [
            ("Express/Koa", "Middleware pipeline"),
            ("Java", "Servlet `FilterChain`"),
            ("ASP.NET", "Middleware pipeline (`UseAuthentication`, etc.)"),
        ],
        "compare": "Order in chain matters; document handler sequence.",
    },
    "Command": {
        "intent": "Encapsulate a request as an object with execute/undo.",
        "problem": "Need queuing, logging, or undo for actions.",
        "solution": "Command objects bind receiver + action; invoker triggers them.",
        "when_use": "Undo/redo, job queues, macro recording, CQRS.",
        "when_not": "Simple callbacks suffice.",
        "libraries": [
            ("Java Swing", "`Action` interface"),
            ("CQRS", "Command handlers in MediatR, Axon"),
            ("Android", "Menu/command pattern in UI toolkit"),
        ],
        "compare": "Commands enable storing and replaying operations.",
    },
    "Interpreter": {
        "intent": "Define grammar representation and an interpreter for sentences in the language.",
        "problem": "Need to evaluate simple domain-specific expressions.",
        "solution": "Expression tree; each node interprets itself recursively.",
        "when_use": "Simple DSLs, rule engines, template expressions.",
        "when_not": "Complex grammars — use parser generators.",
        "libraries": [
            ("Regex", "Engines interpret pattern ASTs"),
            ("SQL", "Parsers build AST then interpret/compile"),
            ("CSS", "Selector engines"),
        ],
        "compare": "Keep grammars small; performance degrades on large trees.",
    },
    "Iterator": {
        "intent": "Provide sequential access to elements without exposing internal structure.",
        "problem": "Clients should not depend on collection representation.",
        "solution": "Iterator interface with `next`/`hasNext` (or language iterators).",
        "when_use": "Custom collections, lazy sequences, tree traversal.",
        "when_not": "Language already provides iterators for your collection.",
        "libraries": [
            ("C++", "STL iterators (`begin`/`end`)"),
            ("Java", "`Iterable`, `Iterator`"),
            ("Python", "`__iter__` / `__next__` protocol"),
            ("C#", "`IEnumerable<T>`"),
        ],
        "compare": "Most modern languages bake iterators into syntax (`for`-`of`, `for`-`in`).",
    },
    "Mediator": {
        "intent": "Define an object that encapsulates how a set of objects interact.",
        "problem": "Many-to-many object references create spaghetti dependencies.",
        "solution": "Colleagues talk only through mediator.",
        "when_use": "Chat rooms, air-traffic control, UI dialog coordination.",
        "when_not": "Few objects with simple relationships.",
        "libraries": [
            ("Redux", "Store mediates state updates"),
            (".NET", "MediatR request/notification bus"),
            ("Spring", "`ApplicationEventPublisher`"),
        ],
        "compare": "Event buses are often mediator implementations.",
    },
    "Memento": {
        "intent": "Capture and restore object state without violating encapsulation.",
        "problem": "Need undo/snapshot without exposing internal fields.",
        "solution": "Originator creates memento; caretaker stores; originator restores.",
        "when_use": "Undo stacks, save games, editor history.",
        "when_not": "State is huge — snapshots become expensive.",
        "libraries": [
            ("Git", "Commits as mementos of repository state"),
            ("Editors", "Undo history stacks"),
            ("Games", "Save/load checkpoint systems"),
        ],
        "compare": "Immutable mementos simplify history management.",
    },
    "Observer": {
        "intent": "Define one-to-many dependency; notify dependents on state change.",
        "problem": "Objects need to react to changes without tight coupling.",
        "solution": "Subject maintains observer list; pushes updates on change.",
        "when_use": "Event systems, MVC views, reactive UIs, pub/sub.",
        "when_not": "Unbounded observers cause memory leaks if not detached.",
        "libraries": [
            ("RxJS", "Observables and operators"),
            ("Node.js", "`EventEmitter`"),
            ("Java", "`PropertyChangeListener`, JavaFX properties"),
            ("Vue", "Reactive dependency tracking"),
        ],
        "compare": "Push vs pull models; consider async/event-loop implications.",
    },
    "State": {
        "intent": "Allow object to alter behavior when internal state changes.",
        "problem": "Large conditionals on state enum in one class.",
        "solution": "State objects implement transitions; context delegates to current state.",
        "when_use": "Order workflows, TCP states, UI modes, vending machines.",
        "when_not": "Two states with trivial differences.",
        "libraries": [
            ("React", "`useReducer` state machines"),
            ("XState", "Explicit state machine library"),
            ("TCP/IP", "Connection state diagram"),
        ],
        "compare": "State pattern vs Strategy: states know transitions; strategies don't.",
    },
    "Strategy": {
        "intent": "Define family of algorithms, encapsulate each, make them interchangeable.",
        "problem": "Many related conditional branches for algorithm variants.",
        "solution": "Context holds strategy interface; runtime selection of concrete strategy.",
        "when_use": "Payment methods, sorting comparators, compression algorithms.",
        "when_not": "Only one algorithm ever used.",
        "libraries": [
            ("Java", "`Comparator<T>`, `Collections.sort`"),
            ("Python", "`sorted(items, key=...)`"),
            ("C++", "Custom comparators for `std::sort`"),
            ("Auth", "Pluggable password hash strategies (bcrypt, argon2)"),
        ],
        "compare": "Strategy is composition; Template Method is inheritance-based variant.",
    },
    "TemplateMethod": {
        "intent": "Define skeleton of algorithm; subclasses override specific steps.",
        "problem": "Duplicate control flow with varying steps.",
        "solution": "Base class defines template method calling abstract/hook steps.",
        "when_use": "Export pipelines, test lifecycle, servlet processing.",
        "when_not": "All steps vary — use Strategy composition instead.",
        "libraries": [
            ("JUnit", "`setUp` / `tearDown` hooks"),
            ("Java", "`HttpServlet.service()` template"),
            ("Django", "Class-based views with method overrides"),
        ],
        "compare": "Hollywood Principle: 'Don't call us, we'll call you.'",
    },
    "Visitor": {
        "intent": "Represent an operation on elements of an object structure without changing classes.",
        "problem": "New operations on stable class hierarchy without modifying nodes.",
        "solution": "Double dispatch: nodes accept visitor; visitor defines per-type methods.",
        "when_use": "AST traversal, compilers, lint rules, export serializers.",
        "when_not": "Hierarchy changes often — every new node updates all visitors.",
        "libraries": [
            ("ESLint", "Rule visitors traverse AST nodes"),
            ("Java", "`Files.walkFileTree` with `FileVisitor`"),
            ("Compilers", "LLVM/Clang visitor passes"),
        ],
        "compare": "Trade-off: easy new operations, hard new node types.",
    },
}


def write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def gen_readme(category: str, name: str) -> str:
    m = META[name]
    display = name.replace("FactoryMethod", "Factory Method").replace("AbstractFactory", "Abstract Factory")
    display = display.replace("ChainOfResponsibility", "Chain of Responsibility").replace("TemplateMethod", "Template Method")
    libs = "\n".join(f"- **{lang}**: {ref}" for lang, ref in m["libraries"])
    return f"""# {display} Pattern

## Intent

{m['intent']}

## Problem / Solution

**Problem:** {m['problem']}

**Solution:** {m['solution']}

## Structure

```mermaid
classDiagram
    class Client
    class {name}
    Client --> {name}
```

## When to Use

{m['when_use']}

## When Not to Use

{m['when_not']}

## In the Wild

{libs}

## Run Examples

```bash
# Java
javac {name}.java && java {name}

# JavaScript
node {name}.js

# TypeScript
npx tsx {name}.ts

# C++
g++ -std=c++17 -o demo {name}.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile={category}/{name}/{name}.cs

# Go
go run {name}.go

# Python
python3 {name}.py
```

## Language Comparison

{m['compare']}
"""


# Implementation generators per pattern - abbreviated in separate module logic below
# We'll import implementations from pattern_impls

if __name__ == "__main__":
    from pattern_impls import IMPLEMENTATIONS  # noqa: F401 - created next

    for category, patterns in PATTERNS.items():
        cat_readme = f"# {category.split('-')[1].title()} Patterns\n\n"
        for name, _ in patterns:
            cat_readme += f"- [{name}]({name}/README.md)\n"
        write(ROOT / category / "README.md", cat_readme)

        for name, _ in patterns:
            folder = ROOT / category / name
            write(folder / "README.md", gen_readme(category, name))
            impl = IMPLEMENTATIONS[name]
            write(folder / f"{name}.java", impl["java"])
            write(folder / f"{name}.js", impl["js"])
            write(folder / f"{name}.ts", impl["ts"])
            write(folder / f"{name}.cpp", impl["cpp"])
            write(folder / f"{name}.cs", impl["cs"])
            write(folder / f"{name}.go", impl["go"])
            write(folder / f"{name}.py", impl["py"])

    print(f"Generated {sum(len(p) for p in PATTERNS.values())} patterns × 7 languages")
