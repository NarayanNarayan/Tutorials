# Memento Pattern

## Intent

Capture and restore object state without violating encapsulation.

## Problem / Solution

**Problem:** Need undo/snapshot without exposing internal fields.

**Solution:** Originator creates memento; caretaker stores; originator restores.

## Structure

```mermaid
classDiagram
    class Client
    class Memento
    Client --> Memento
```

## When to Use

Undo stacks, save games, editor history.

## When Not to Use

State is huge — snapshots become expensive.

## In the Wild

- **Git**: Commits as mementos of repository state
- **Editors**: Undo history stacks
- **Games**: Save/load checkpoint systems

## Run Examples

```bash
# Java
javac Memento.java && java Memento

# JavaScript
node Memento.js

# TypeScript
npx tsx Memento.ts

# C++
g++ -std=c++17 -o demo Memento.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/Memento/Memento.cs

# Go
go run Memento.go

# Python
python3 Memento.py
```

## Language Comparison

Immutable mementos simplify history management.
