# Observer Pattern

## Intent

Define one-to-many dependency; notify dependents on state change.

## Problem / Solution

**Problem:** Objects need to react to changes without tight coupling.

**Solution:** Subject maintains observer list; pushes updates on change.

## Structure

```mermaid
classDiagram
    class Client
    class Observer
    Client --> Observer
```

## When to Use

Event systems, MVC views, reactive UIs, pub/sub.

## When Not to Use

Unbounded observers cause memory leaks if not detached.

## In the Wild

- **RxJS**: Observables and operators
- **Node.js**: `EventEmitter`
- **Java**: `PropertyChangeListener`, JavaFX properties
- **Vue**: Reactive dependency tracking

## Run Examples

```bash
# Java
javac Observer.java && java Observer

# JavaScript
node Observer.js

# TypeScript
npx tsx Observer.ts

# C++
g++ -std=c++17 -o demo Observer.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Observer/Observer.cs

# Go
go run Observer.go

# Python
python3 Observer.py
```

## Language Comparison

Push vs pull models; consider async/event-loop implications.
